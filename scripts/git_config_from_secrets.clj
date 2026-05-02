(ns git-config-from-secrets
  (:require
   [babashka.fs :as fs]
   [babashka.process :refer [sh]]
   [clojure.edn :as edn]
   [clojure.string :as str]))

(def ^:private home-dir "Home directory" (System/getenv "HOME"))

(def ^:private config-file "Config file" (System/getenv "PROFILE"))

; (def ^:private config-file "Config file" (str home-dir "/.config/secrets/info.edn"))

(def ^:private log-dir "Log directory" (str home-dir "/.cache/home-manager"))

(def ^:private log-file "Log file" (str log-dir "/git-from-secrets.log"))

; (fs/exists? env-file)

(defn get-edn-from-file "Function to get edn structure" [filepath]
  (-> filepath
      slurp
      edn/read-string))

;; Create directory
(when (not (fs/directory? log-dir))
  (fs/create-dirs log-dir))

(when (not (fs/exists? log-file))
  (fs/create-file log-file))

(spit log-file "")

(defn log
  "Logging"
  [& xs]
  (spit log-file (str (str/join " " xs) "\n") :append true))

(def ^:private max-wait-ms 5000)
(def ^:private wait-step-ms 250)
(def ^:private post-wait-sleep-ms 2000)

(defn wait-for-file [path]
  (loop [elapsed 0]
    (if (fs/exists? path)
      (do
        (when (pos? post-wait-sleep-ms)
          (Thread/sleep post-wait-sleep-ms))
        true)
      (if (>= elapsed max-wait-ms)
        false
        (do
          (Thread/sleep wait-step-ms)
          (recur (+ elapsed wait-step-ms)))))))

(def ^:private config-structure (when (wait-for-file config-file)
                                  (get-edn-from-file config-file)))

(defn first-present [m & ks]
  (some #(get m %) ks))

(defn present-string? [v]
  (and (string? v) (not (str/blank? v))))

(def ^:private git-name (first-present config-structure :git/name :git-name))
(def ^:private git-email (first-present config-structure :git/email :git-email))
(def ^:private git-signing-key (first-present config-structure :git/signing-key :git-signing-key))
(def ^:private git-sign (boolean (first-present config-structure :git/sign :git-sign)))

(defn kw->git-key [k]
  (str (namespace k) "." (name k)))

(defn git-config-cmds [m]
  (for [[k v] m]
    ["git" "config" "--global" (kw->git-key k) (str v)]))

(log "[gitConfigFromSecrets] start")
(when-not config-structure
  (log "[gitConfigFromSecrets] missing" config-file "- skipping")
  (System/exit 0))

(->> (cond-> {:core/commitgraph true
              :fetch/writecommitgraph true
              :gc/writecommitgraph true}
       (present-string? git-name)
       (assoc :user/name git-name)

       (present-string? git-email)
       (assoc :user/email git-email)

       (present-string? git-signing-key)
       (assoc :user/signingkey git-signing-key)

       git-sign
       (assoc :commit/gpgsign true))

      ; credential.helper=osxkeychain
      ; http.sslcainfo=/etc/ssl/cert.pem
     git-config-cmds
     (map (fn [cmd]
            (apply sh cmd)))
     dorun)
