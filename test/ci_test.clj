(ns test.ci-test
  (:require [babashka.fs :as fs]
            [babashka.process :as process]
            [cheshire.core :as json]
            [clojure.string :as str]
            [clojure.test :refer [deftest is]]
            [scripts.ci.build :as build]
            [scripts.ci.report :as report]))

(def context
  {:matrix {:include [{:system "linux" :profiles ["eris" "hypnos"]}
                      {:system "darwin" :profiles ["oneiros"]}]}
   :jobs [{:name "Build linux" :html_url "linux-job"}]
   :run-url "run" :owner "owner" :sha "1234567890" :result "failure"})

(deftest reject-invalid-profiles
  (doseq [profiles [nil [] "eris" ["oneiros" "../bad"] ["-a"]]]
    (is (thrown? Exception (build/build-all profiles nil)))))

(deftest build-and-report
  (fs/with-temp-dir [dir {}]
    (let [file (fs/file dir "linux.json")
          calls (atom [])]
      (with-redefs [process/shell (fn [& args]
                                    (swap! calls conj (last args))
                                    {:exit (if (= "eris" (last args)) 1 0)})]
        (is (false? (build/build-all ["eris" "hypnos"] file)))
        (is (= ["eris" "hypnos"] @calls))
        (let [results (json/parse-string (slurp file) true)
              text (report/render (assoc context :results-dir dir))]
          (is (= [false true] (mapv :success results)))
          (is (every? #(<= 0 (:duration-ms %)) results))
          (is (str/includes? text "[eris](linux-job) | linux | failure"))
          (is (str/includes? text "[hypnos](linux-job) | linux | success"))
          (is (str/includes? text "[oneiros](run) | darwin | not reported | —")))
        (is (true? (build/build-all ["hypnos"] file)))))))

(deftest unavailable-command
  (with-redefs [process/shell (fn [& _] (throw (ex-info "missing Just" {})))]
    (is (false? (:success (build/build-profile "eris"))))))

(deftest report-discovery-failure
  (let [text (report/render (assoc context :matrix nil))]
    (is (str/includes? text "**failure** for 1234567"))
    (is (str/includes? text "[Discovery](run)"))))

(deftest format-duration
  (is (= "3m 05s" (report/duration 185999)))
  (is (= "0m 00s" (report/duration 0)))
  (is (= "—" (report/duration nil))))
