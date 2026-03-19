;;; org/base.el --- Org-mode tweaks -*- lexical-binding: t; -*-

(use-package ob-typescript
  :ensure (:wait t)
  :after org
  :config
  (add-to-list 'org-src-lang-modes '("typescript" . typescript-ts)))

(use-package org-sql
  :ensure t)


;; FIX: Format
(use-package org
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
  (org-hide-emphasis-markers t)
  :config
  (setq-default org-tags-exclude-from-inheritance '("crypt"))
  (setq-default org-crypt-key "B7E8EA4B456F5C35")
  (setq-default epg-pinentry-mode 'loopback)
  (org-crypt-use-before-save-magic)
  (require 'ob-typescript)

    ; FIX: Review all emacs config
    ; (setq org-babel-command "python")
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((C        . t)
     (dot        . t)
     (clojure    . t)
     (emacs-lisp . t)
     (haskell    . t)
     (js         . t)
     (latex      . t)
     (sql        . t)
     (lisp       . t)
     (python     . t)
     (shell      . t)
     (typescript . t))))
