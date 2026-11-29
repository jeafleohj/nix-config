(ns scripts-test
  (:require [babashka.fs :as fs]
            [babashka.process :as process]
            [clojure.edn :as edn]
            [clojure.test :refer [deftest is run-tests]]
            [clojure.string :as str]
            [scripts.secrets :as secrets])
  (:import [java.util.concurrent CountDownLatch TimeUnit]))

(load-file "scripts/git_config_from_secrets.clj")
(alias 'git 'git-config-from-secrets)

(defn with-temp-dir [f]
  (let [dir (fs/create-temp-dir {:prefix "nix-scripts-test-"})]
    (try (f dir) (finally (fs/delete-tree dir)))))

(deftest initialized-profile-is-private
  (with-temp-dir
    (fn [dir]
      (let [repo (str (fs/cwd))
            result @(process/process
                     ["sh" "-c" "umask 022; exec bb -cp \"$1\" -m scripts.secrets init" "_" repo]
                     {:dir (str dir) :out :string :err :string})
            profile (fs/path dir "secrets/info/profile.edn.sops")]
        (is (zero? (:exit result)) (:err result))
        (is (= "rw-------" (fs/posix->str (fs/posix-file-permissions profile)))
            "New plaintext profiles must be private even with umask 022")))))

(deftest initialization-preserves-existing-profile
  (with-temp-dir
    (fn [dir]
      (let [profile (str (fs/path dir "profile.edn.sops"))
            original "existing encrypted profile"]
        (spit profile original)
        (with-redefs [secrets/secret profile]
          (with-out-str (secrets/init!)))
        (is (= original (slurp profile))
            "Initializing again must never overwrite an existing profile")))))

(deftest concurrent-initialization-succeeds
  (with-temp-dir
    (fn [dir]
      (let [profile (str (fs/path dir "profile.edn.sops"))
            missing-checks (CountDownLatch. 2)
            exists? fs/exists?
            init (fn []
                   (future
                     (try
                       (with-out-str (secrets/init!))
                       :ok
                       (catch Exception error error))))]
        (with-redefs [secrets/secret profile
                      fs/exists? (fn [path & options]
                                   (let [present? (apply exists? path options)]
                                     ;; Both invocations must see the profile missing.
                                     (when (and (= profile (str path)) (not present?))
                                       (.countDown missing-checks)
                                       (when-not (.await missing-checks 5 TimeUnit/SECONDS)
                                         (throw (ex-info "Timed out waiting for both initializers" {}))))
                                     present?))]
          (is (= [:ok :ok] (mapv deref [(init) (init)]))))
        (is (= {:git/name "Your Name"
                :git/email "you@example.com"
                :git/sign true
                :git/signing-key ""
                :github/user "your-user"
                :github/email "you@example.com"
                :github/token ""}
               (edn/read-string (slurp profile))))
        (is (= "rw-------" (fs/posix->str (fs/posix-file-permissions profile))))))))

(deftest initialization-can-retry-after-failed-write
  (with-temp-dir
    (fn [dir]
      (let [profile (str (fs/path dir "profile.edn.sops"))
            write-profile! spit]
        (with-redefs [secrets/secret profile]
          (with-redefs [clojure.core/spit (fn [path _]
                                          (write-profile! path "{:git/name")
                                          (is (not (fs/exists? profile))
                                              "The final profile must stay hidden during a partial write")
                                          (throw (ex-info "Template write failed" {})))]
            (is (thrown-with-msg? clojure.lang.ExceptionInfo #"Template write failed"
                                  (with-out-str (secrets/init!)))))
          (is (empty? (fs/list-dir dir))
              "A failed write must leave neither a profile nor a temporary file")
          (with-out-str (secrets/init!))
          (is (= "Your Name" (:git/name (edn/read-string (slurp profile))))))))))

(deftest signing-is-mandatory
  (doseq [profile [nil {} {:git/sign false} {:git-sign false}
                   {:git/sign false :git-sign true}]]
    (let [settings (git/managed-config profile "/nix/store/test/bin/gpg")]
      (is (= "true" (get settings "commit.gpgsign")))
      (is (= "openpgp" (get settings "gpg.format")))
      (is (= "/nix/store/test/bin/gpg" (get settings "gpg.program"))))))

(deftest identity-compatibility
  (let [settings (git/managed-config {:git/name "New" :git-name "Old"
                                      :git-email "old@example.com"
                                      :git-signing-key "TEST-KEY"} "gpg")]
    (is (= "New" (get settings "user.name")))
    (is (= "old@example.com" (get settings "user.email")))
    (is (= "TEST-KEY" (get settings "user.signingkey"))))
  (is (false? (git/first-present {:new false :old true} :new :old)))
  (is (not (contains? (git/managed-config {:git/name " "} "gpg") "user.name"))))

(deftest profile-validation
  (with-temp-dir
    (fn [dir]
      (let [profile (str (fs/path dir "profile.edn"))]
        (is (nil? (git/read-profile profile 0)))
        (spit profile "{:git/name \"Test\"}")
        (is (= {:git/name "Test"} (git/read-profile profile 0)))
        (spit profile "{:git/name \"Test\"} ; trailing comment\n")
        (is (= {:git/name "Test"} (git/read-profile profile 0))
            "Whitespace and comments after the map remain valid EDN")
        (spit profile "[]")
        (is (thrown? Exception (git/read-profile profile 0)))))))

(deftest profile-rejects-trailing-content
  (with-temp-dir
    (fn [dir]
      (let [profile (str (fs/path dir "profile.edn"))]
        (spit profile "{:git/name \"Test\"} {:git/email \"ignored@example.com\"}")
        (is (thrown? clojure.lang.ExceptionInfo (git/read-profile profile 0))
            "A profile must contain exactly one EDN map")))))

(deftest encrypted-status
  (with-temp-dir
    (fn [dir]
      (let [path (str (fs/path dir "profile.sops"))]
        (is (false? (secrets/encrypted? path)))
        (spit path "{:git/name \"Test\"}")
        (is (false? (secrets/encrypted? path)))
        (spit path "{\"data\":\"ENC[AES256_GCM,data:test]\",\"sops\":{\"version\":\"3\"}}")
        (is (true? (secrets/encrypted? path)))))))

(deftest sops-invocation
  (with-redefs [secrets/merged-env (constantly {"SOPS_CONFIG" "custom.yaml"})
                secrets/secret "test.edn.sops"
                fs/exists? (constantly true)]
    (let [calls (atom [])]
      (with-redefs [secrets/run! #(swap! calls conj (vec %&))
                    secrets/run-allow! #(swap! calls conj (vec %&))]
        (secrets/decrypt!)
        (secrets/edit!)
        (is (= ["sops" "--config" "custom.yaml" "--input-type" "binary"
                "--output-type" "binary" "-d" "test.edn.sops"] (first @calls)))
        (is (= [200] (first (second @calls))))))))

(deftest process-failures-propagate
  (let [messages (atom [])]
    (with-redefs [process/process (fn [& _] (delay {:exit 7}))]
      (is (thrown? Exception (git/apply-config! "git" {"commit.gpgsign" "true"}
                                              #(swap! messages conj %))))
      (is (str/includes? (first @messages) "commit.gpgsign")))))

(deftest activation-entry-point
  (with-temp-dir
    (fn [dir]
      (let [profile (str (fs/path dir "profile.edn"))
            config (str (fs/path dir "gitconfig"))
            script (str (fs/absolutize "scripts/git_config_from_secrets.clj"))
            env {"HOME" (str dir) "PROFILE" profile "GIT_CONFIG_GLOBAL" config
                 "GIT_CONFIG_NOSYSTEM" "1" "GIT_PROGRAM" (str (fs/which "git"))
                 "GPG_PROGRAM" "/nix/store/test/bin/gpg"}
            read-setting (fn [key]
                           (str/trim (:out @(process/process
                                            ["git" "config" "--file" config "--get" key]
                                            {:out :string :err :string}))))]
        (spit profile "{:git/name \"Test\" :git/email \"test@example.com\" :git/sign false}")
        (spit config "[commit]\n gpgsign = false\n[gpg]\n format = ssh\n[custom]\n keep = preserved\n")
        ;; Invoke from outside the repository, as activation can do.
        (is (zero? (:exit @(process/process ["bb" script]
                                            {:dir (str dir) :extra-env env :out :string :err :string}))))
        (is (= "true" (read-setting "commit.gpgsign")))
        (is (= "openpgp" (read-setting "gpg.format")))
        (is (= "/nix/store/test/bin/gpg" (read-setting "gpg.program")))
        (is (= "/nix/store/test/bin/gpg" (read-setting "gpg.openpgp.program")))
        (is (= "Test" (read-setting "user.name")))
        (is (= "preserved" (read-setting "custom.keep")))
        (spit profile "{:git/name \"SECRET-PARSER-ERROR\"")
        (let [result @(process/process ["bb" script]
                                      {:dir (str dir) :extra-env env :out :string :err :string})
              log (slurp (str (fs/path dir ".cache/home-manager/git-from-secrets.log")))]
          (is (not (zero? (:exit result))))
          (is (not (str/includes? (str (:err result) log) "SECRET-PARSER-ERROR"))))))))

(let [{:keys [fail error]} (run-tests 'scripts-test)]
  (when (pos? (+ fail error)) (System/exit 1)))
