(ns scripts.secrets
  (:require
   [babashka.fs :as fs]
   [babashka.process :refer [shell]]
   [clojure.string :as str]
   [cheshire.core :as json])
  (:import [java.nio.file FileAlreadyExistsException]))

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

(defn encrypted? [path]
  (boolean
   (when (fs/exists? path)
     (try
       (let [document (json/parse-string (slurp path) true)]
         (and (map? (:sops document))
              (string? (:data document))
              (str/starts-with? (:data document) "ENC[")))
       (catch Exception _ false)))))

(defn merged-env []
  (let [base (into {} (System/getenv))
        base (if (and home-dir (not (contains? base "HOME")))
               (assoc base "HOME" home-dir)
               base)
        ;; ensure some editor exists for sops if none provided
        base (if (or (contains? base "SOPS_EDITOR") (contains? base "EDITOR"))
               base
               (assoc base "SOPS_EDITOR" "vi"))]
    (merge env-overrides base)))

(defn execute!
  "Run an argument vector, preserving the caller environment and exit status."
  [args {:keys [out allowed] :or {out :inherit allowed #{0}}}]
  (let [result (apply shell {:env (merged-env) :out out :err :inherit :continue true} args)]
    (when-not (contains? allowed (:exit result))
      (System/exit (:exit result)))
    result))

(defn run! [& args]
  (execute! args {}))

(defn run-allow! [allowed & args]
  (execute! args {:allowed (conj (set allowed) 0)}))

(defn sops-args [& args]
  (into ["sops" "--config" (get (merged-env) "SOPS_CONFIG")
         "--input-type" "binary" "--output-type" "binary"] args))

(defn init! []
  (let [dir (fs/parent secret)]
    (fs/create-dirs dir)
    (when-not (fs/exists? secret)
      (let [temp (fs/create-temp-file {:dir dir :posix-file-permissions "rw-------"})]
        (try
          (spit (str temp) "{:git/name \"Your Name\"\n :git/email \"you@example.com\"\n :git/sign true\n :git/signing-key \"\"\n\n :github/user \"your-user\"\n :github/email \"you@example.com\"\n :github/token \"\"}\n")
          ;; Publish the complete template without replacing a competing profile.
          (try
            (fs/create-link secret temp)
            (catch FileAlreadyExistsException _ nil))
          (finally
            (fs/delete-if-exists temp))))))
  (println (str secret " ready (edit values, then: bb secrets:encrypt)")))

(defn encrypt! []
  (need (fs/exists? secret) (str "Missing " secret " (run: bb secrets:init)"))
  (need (fs/exists? (get (merged-env) "SOPS_CONFIG"))
        (str "Missing " (get (merged-env) "SOPS_CONFIG") " (set recipients)"))
  (if (encrypted? secret)
    (println "File appears ENCRYPTED:" secret)
    (do
      (println "Encrypting as binary...")
      (apply run! (sops-args "-e" "-i" secret))
      (println "Encrypted:" secret))))

(defn status! []
  (need (fs/exists? secret) (str "Missing " secret))
  (println (if (encrypted? secret) (str secret " appears ENCRYPTED")
               (str secret " appears PLAINTEXT (encrypt with: bb secrets:encrypt)"))))

(defn decrypt! []
  (need (fs/exists? secret) (str "Missing " secret))
  (apply run! (sops-args "-d" secret)))

(defn edit! []
  (need (fs/exists? secret) (str "Missing " secret " (run: bb secrets:init)"))
  (need (fs/exists? (get (merged-env) "SOPS_CONFIG"))
        (str "Missing " (get (merged-env) "SOPS_CONFIG") " (set recipients)"))
  ;; sops exits 200 when file didn't change; treat as success
  (apply run-allow! [200] (sops-args secret)))

(defn key! []
  (let [key-file (get (merged-env) "SOPS_AGE_KEY_FILE")]
    (need (fs/exists? key-file) (str "Missing " key-file " (generate with: age-keygen -o " key-file ")"))
    (run! "age-keygen" "-y" key-file)))

(defn apply! []
  ;; Keep platform selection and target overrides in the existing Just recipe.
  (run! "just" "switch")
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
