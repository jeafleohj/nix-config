(ns scripts.ci.report
  (:require [babashka.fs :as fs]
            [cheshire.core :as json]
            [clojure.string :as str]))

(defn duration [ms]
  (if (and (integer? ms) (not (neg? ms)))
    (format "%dm %02ds" (quot ms 60000) (mod (quot ms 1000) 60))
    "—"))

(defn read-results [dir system]
  (let [file (fs/file dir (str system ".json"))]
    (when (fs/regular-file? file)
      (into {} (map (juxt :profile identity))
            (json/parse-string (slurp file) true)))))

(defn render [{:keys [matrix jobs results-dir run-url result sha owner]}]
  (let [links (into {} (map (juxt :name :html_url)) jobs)
        rows (for [{:keys [system profiles]} (:include matrix)
                   :let [results (read-results results-dir system)
                         url (get links (str "Build " system) run-url)]
                   profile profiles
                   :let [{:keys [success duration-ms]} (get results profile)]]
               (format "| [%s](%s) | %s | %s | %s |"
                       profile url system
                       (case success true "success" false "failure" "not reported")
                       (duration duration-ms)))]
    (str "@" owner " — [Nix builds](" run-url ") **" result "** for " (subs sha 0 7)
         "\n\n| Profile logs | System | Result | Duration |\n"
         "| --- | --- | --- | ---: |\n"
         (if (seq rows)
           (str/join "\n" rows)
           (str "| [Discovery](" run-url ") | — | failed | — |")))))

(defn -main [dir]
  (let [env #(System/getenv %)]
    (println
     (render {:matrix (json/parse-string (env "MATRIX") true)
              :jobs (mapcat :jobs (json/parse-string (slurp *in*) true))
              :results-dir dir
              :run-url (str (env "GITHUB_SERVER_URL") "/" (env "GITHUB_REPOSITORY")
                            "/actions/runs/" (env "GITHUB_RUN_ID"))
              :owner (env "GITHUB_REPOSITORY_OWNER")
              :result (env "RESULT")
              :sha (env "HEAD_SHA")}))))
