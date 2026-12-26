(ns scripts.ci.build
  (:require [babashka.process :refer [shell]]
            [cheshire.core :as json]))

(defn build-profile [profile]
  (println (str "::group::Build " profile))
  (let [start (System/nanoTime)
        success (try
                  (zero? (:exit (shell {:continue true}
                                       "just" "-f" "artefacts/just/justfile" "build" profile)))
                  (catch Exception e
                    (binding [*out* *err*] (println (ex-message e)))
                    false)
                  (finally (println "::endgroup::")))]
    (println profile (if success "passed" "failed"))
    {:profile profile :success success
     :duration-ms (quot (- (System/nanoTime) start) 1000000)}))

(defn build-all [profiles output]
  (when-not (and (sequential? profiles) (seq profiles)
                 (every? #(and (string? %) (re-matches #"[a-zA-Z0-9][a-zA-Z0-9._-]*" %)) profiles))
    (throw (ex-info "Expected a non-empty list of profile names" {})))
  (let [results (mapv build-profile profiles)
        data (json/generate-string results)]
    (if output (spit output data) (println data))
    (every? :success results)))

(defn -main [& args]
  (let [profiles (or (seq args) (json/parse-string (System/getenv "PROFILES")))]
    (when-not (build-all profiles (System/getenv "RESULTS_FILE"))
      (System/exit 1))))
