;;; org/roam.el --- Org-roam minimal setup -*- lexical-binding: t; -*-

(use-package org-roam
  :ensure t
  :init
  ;; Default notes location (customize to taste)
  (setq org-roam-directory (expand-file-name "~/Dropbox/orgfiles"))
  (make-directory org-roam-directory t)
  ;; Put the DB in XDG state so the repo stays clean
  (let* ((state (expand-file-name "~/.local/state/org-roam/")))
    (make-directory state t)
    (setq org-roam-db-location (expand-file-name "org-roam.db" state)))
  ;; Prefer Emacs 29+ builtin sqlite connector (no external binary)
  (when (fboundp 'sqlite-available-p)
    (when (sqlite-available-p)
      (setq org-roam-db-connector 'sqlite-builtin)))
  :config
  (org-roam-db-autosync-mode t)
  ;; Sensible default capture
  (setq org-roam-capture-templates
        '(("d" "default" plain "%?"
           :if-new (file+head "%<%Y%m%d%H%M%S>-${slug}.org" "#+title: ${title}\n\n")
           :unnarrowed t)
          ("e" "encrypted" plain "%?"
            :target (file+head "%<%Y%m%d%H%M%S>-${slug}.org.gpg"
                               "# -*- mode: org; epa-file-encrypt-to: (\"leohjaf@gmail.com\") -*-\n#+title: ${title}\n\n"))
          ("w" "work" plain "%?"
                     :if-new (file+head "work/%<%Y%m%d%H%M%S>-${slug}.org" "#+title: ${title}\n\n")
                     :unnarrowed t)))

  ;; Leader key bindings (requires general.el loaded in editor/general.el)
  (when (fboundp 'my/leader)
    (my/leader
      "n"  '(:ignore t :which-key "notes")
      "nf" '(org-roam-node-find :which-key "find node")
      "ni" '(org-roam-node-insert :which-key "insert link"
             "nc" '(org-roam-capture :which-key "capture")
             "nl" '(org-roam-buffer-toggle :which-key "backlinks")))))
  
  

;;; org/roam.el ends here
