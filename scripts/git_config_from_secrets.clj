(ns git-config-from-secrets
  (:require [babashka.fs :as fs]
            [babashka.process :as process]
            [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.string :as str]))

(defn first-present [m & ks]
  (when-let [k (first (filter #(contains? m %) ks))]
    (get m k)))

(defn present-string? [v]
  (and (string? v) (not (str/blank? v))))

(defn managed-config
  "Build managed Git settings. Commit signing always uses OpenPGP."
  [profile gpg-program]
  (reduce (fn [settings [git-key keys]]
            (let [value (apply first-present profile keys)]
              (cond-> settings
                (present-string? value) (assoc git-key value))))
          {"core.commitgraph" "true"
           "fetch.writecommitgraph" "true"
           "gc.writecommitgraph" "true"
           "commit.gpgsign" "true"
           "gpg.format" "openpgp"
           "gpg.program" gpg-program
           "gpg.openpgp.program" gpg-program}
          [["user.name" [:git/name :git-name]]
           ["user.email" [:git/email :git-email]]
           ["user.signingkey" [:git/signing-key :git-signing-key]]]))

(defn- read-profile-map [path]
  (with-open [reader (java.io.PushbackReader. (io/reader path))]
    (let [eof (Object.)
          profile (edn/read {:eof eof} reader)]
      (when-not (map? profile)
        (throw (ex-info "Profile must be an EDN map" {})))
      (when-not (identical? eof (edn/read {:eof eof} reader))
        (throw (ex-info "Profile must contain exactly one EDN map" {})))
      profile)))

(defn read-profile
  "Wait briefly for sops-nix materialization; never log profile contents."
  [path timeout-ms]
  (when (present-string? path)
    (loop [remaining timeout-ms]
      (cond
        (fs/exists? path)
        (read-profile-map path)

        (pos? remaining)
        (let [delay-ms (min 250 remaining)]
          (Thread/sleep delay-ms)
          (recur (- remaining delay-ms)))

        :else nil))))

(defn apply-config! [git settings log!]
  (doseq [[key value] (sort-by key settings)]
    (let [{:keys [exit]} @(process/process [git "config" "--global" key value]
                                           {:out :string :err :string})]
      (when-not (zero? exit)
        (log! (str "failed to set " key " (exit " exit ")"))
        (throw (ex-info "Git configuration failed" {:exit exit}))))))

(defn -main [& _]
  (let [home (or (System/getenv "HOME") (System/getProperty "user.home"))
        path (or (System/getenv "PROFILE") (str home "/.config/secrets/info.edn"))
        log-dir (str home "/.cache/home-manager")
        log-file (str log-dir "/git-from-secrets.log")
        git (or (System/getenv "GIT_PROGRAM") "git")
        gpg (or (System/getenv "GPG_PROGRAM") "gpg")]
    (fs/create-dirs log-dir)
    (spit log-file "[gitConfigFromSecrets] start\n")
    (let [log! #(spit log-file (str "[gitConfigFromSecrets] " % "\n") :append true)]
      (try
        (let [profile (read-profile path 5000)]
          (when-not profile
            (log! "profile missing; applying mandatory signing settings without identity"))
          (apply-config! git (managed-config profile gpg) log!)
          (log! "complete"))
        (catch Exception _
          ;; EDN parser errors may contain secret values, so keep diagnostics generic.
          (log! "activation failed; check profile syntax, Git executable, and config permissions")
          (binding [*out* *err*]
            (println "Git configuration failed; see" log-file))
          (System/exit 1))))))

;; Preserve the direct-file invocation used by Home Manager without load-time effects.
(when (= *file* (System/getProperty "babashka.file"))
  (-main))
