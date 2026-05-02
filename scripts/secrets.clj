;;;; #!/usr/bin/env bb
(ns scripts.secrets
  (:require
   [babashka.fs :as fs]
   [babashka.process :refer [shell]]
   [clojure.string :as str]))

(def secret "secrets/info/profile.edn.sops")
(def sops-config "secrets/.sops.yaml")
(def home-dir (or (System/getenv "HOME") (System/getProperty "user.home")))
(def age-key (str home-dir "/.config/sops/age/keys.txt"))
(def env-overrides {"SOPS_CONFIG" sops-config
                    "SOPS_AGE_KEY_FILE" age-key})

(defn fail [msg]
  (binding [*out* *err*]
    (println msg))
  (System/exit 1))

(defn need [pred msg]
  (when-not pred (fail msg)))

(defn encrypted? [p]
  (when (fs/exists? p)
    (let [txt (slurp p)]
      (or (re-find #"(?m)^(sops:|sops_)" txt)
          (str/includes? txt "-----BEGIN AGE ENCRYPTED FILE-----")))))

(defn json-wrapped? [p]
  (when (fs/exists? p)
    (some->> (slurp p)
             (str/split-lines)
             (remove #(re-matches #"\s*(#.*)?$" %))
             (first)
             (str/trim)
             (#(str/starts-with? % "{")))))

(defn merged-env []
  (let [base (into {} (System/getenv))
        base (if (and home-dir (not (contains? base "HOME")))
               (assoc base "HOME" home-dir)
               base)
        ;; ensure some editor exists for sops if none provided
        base (if (or (contains? base "SOPS_EDITOR") (contains? base "EDITOR"))
               base
               (assoc base "SOPS_EDITOR" "vi"))]
    (merge base env-overrides)))

(defn run! [& args]
  (let [{:keys [exit]} (apply shell {:env (merged-env) :out :inherit :err :inherit :continue true} args)]
    (when (not (zero? exit))
      (System/exit exit))))

(defn run-allow! [allowed & args]
  (let [{:keys [exit]} (apply shell {:env (merged-env) :out :inherit :err :inherit :continue true} args)
        allowed-set (set allowed)]
    (when (and (not (zero? exit)) (not (contains? allowed-set exit)))
      (System/exit exit))))

(defn capture! [& args]
  (let [{:keys [exit out]} (apply shell {:env (merged-env) :out :string :err :inherit :continue true} args)]
    (when (not (zero? exit))
      (System/exit exit))
    out))

(defn init! []
  (fs/create-dirs (fs/parent secret))
  (when-not (fs/exists? secret)
    (spit secret "{:git/name \"Your Name\"\n :git/email \"you@example.com\"\n :git/sign false\n :git/signing-key \"\"\n\n :github/user \"your-user\"\n :github/email \"you@example.com\"\n :github/token \"\"}\n"))
  (println (str secret " ready (edit values, then: bb secrets:encrypt)")))

(defn encrypt! []
  (need (fs/exists? secret) (str "Missing " secret " (run: bb secrets:init)"))
  (need (fs/exists? sops-config) (str "Missing " sops-config " (set recipients)"))
  (if (encrypted? secret)
    (println "File appears ENCRYPTED:" secret)
    (do
      (println "Encrypting as binary...")
      (run! "sops" "--input-type" "binary" "--output-type" "binary" "-e" "-i" secret)
      (println "Encrypted:" secret))))

(defn status! []
  (need (fs/exists? secret) (str "Missing " secret))
  (println (if (encrypted? secret) (str secret " appears ENCRYPTED")
               (str secret " appears PLAINTEXT (encrypt with: bb secrets:encrypt)"))))

(defn decrypt! []
  (need (fs/exists? secret) (str "Missing " secret))
  (run! "sops" "-d" secret))

;; FIX: Correct input-type and output-type
(defn edit! []
  (need (fs/exists? secret) (str "Missing " secret " (run: bb secrets:init)"))
  (need (fs/exists? sops-config) (str "Missing " sops-config " (set recipients)"))
  ;; sops exits 200 when file didn't change; treat as success
  (run-allow! [200] "sops" "--input-type" "binary" "--output-type" "binary" secret))

(defn key! []
  (need (fs/exists? age-key) (str "Missing " age-key " (generate with: age-keygen -o " age-key ")"))
  (run! "age-keygen" "-y" age-key))

(defn apply! []
  ;; Apply via nix-darwin on macOS, HM on Linux (match Justfile)
  (let [os-name (-> (capture! "uname" "-s") str/trim)]
    (if (= os-name "Darwin")
      (run! "sudo" "-H" "nix" "run" "nix-darwin" "--" "switch" "--flake" ".#darwin")
      (run! "nix" "run" "home-manager/master" "--" "switch" "--flake" ".#linux")))
  (println "Materialized (if configured): ~/.config/secrets/info.edn"))

(defn -main [& [cmd]]
  (case cmd
    "init"    (init!)
    "encrypt" (encrypt!)
    "status"  (status!)
    "decrypt" (decrypt!)
    "edit"    (edit!)
    "key"     (key!)
    "apply"   (apply!)
    (do
      (println "Usage: bb -cp . -m scripts.secrets <init|encrypt|status|decrypt|edit|key|apply>")
      (System/exit 2))))
