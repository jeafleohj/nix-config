;;; lang-clojure.el ---                              -*- lexical-binding: t; -*-

;; Copyright (C) 2026  Jhony

;; Author: Jhony <jhony@jeaf-mbp.local>
;; Keywords: 

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; 


;;; Code:

(use-package clojure-mode
  :ensure (:wait t))

(use-package cider
  :ensure (:wait t)
  :after clojure-mode
  :commands (cider-jack-in cider-connect cider-connect-clj cider-connect-cljs)
  :config
  (setq cider-preferred-build-tool 'clojure-cli
        cider-repl-display-help-banner nil))
  

(use-package ob-clojure
  :ensure nil
  :after org
  :config
  (setq org-babel-clojure-backend 'cider))


(provide 'lang-clojure)
;;; lang-clojure.el ends here
