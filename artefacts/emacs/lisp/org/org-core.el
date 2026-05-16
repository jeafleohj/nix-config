;;; org-core.el ---                                  -*- lexical-binding: t; -*-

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

(use-package org
  :init
  (setq org-directory (expand-file-name "~/Dropbox/orgfiles")
        org-id-locations-file (expand-file-name ".org-id-locations" org-directory)
        org-default-notes-file (expand-file-name "inbox.org" org-directory)
        org-babel-clojure-backend 'cider)
  :custom
  (org-startup-indented t)
  (org-adapt-indentation nil)
  (org-confirm-babel-evaluate nil)
  (org-hide-emphasis-markers t)
  (org-edit-src-content-indentation 0)
  (org-ellipsis "⤵")
  (org-hide-leading-stars t)
  (org-log-done t)
  (org-list-allow-alphabetical t)
  (org-src-window-setup 'current-window)
  (org-todo-keywords '((sequence 
                        "TODO(t)"
                        "INPROGRESS(i)"
                        "WAITING(w)"
                        "|"
                        "DONE(d)"
                        "CANCELLED(c)")))
  (org-src-tab-acts-natively t)
  (org-src-fontify-natively t)
  :config
  (make-directory org-directory t)
  (setq-default org-tags-exclude-from-inheritance '("crypt"))
  (setq-default org-crypt-key "B7E8EA4B456F5C35")
  (setq-default epg-pinentry-mode 'loopback)
  (org-crypt-use-before-save-magic)
  (require 'ob-clojure)
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((C          . t)
     (clojure    . t)
     (emacs-lisp . t)
     (js         . t)
     (lisp       . t)
     (python     . t)
     (shell      . t)
     (sql        . t))))

(use-package ob-typescript
  :ensure (:wait t)
  :after org
  :config
  (add-to-list 'org-src-lang-modes '("typescript" . typescript-ts))
  (add-to-list 'org-babel-load-languages '(typescript . t))
  (org-babel-do-load-languages 'org-babel-load-languages org-babel-load-languages))

(provide 'org-core)
;;; org-core.el ends here
