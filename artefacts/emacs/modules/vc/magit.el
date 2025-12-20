;;; vc/magit.el --- Magit config -*- lexical-binding: t; -*-

(elpaca (transient :host github :repo "magit/transient"))
(elpaca (with-editor :host github :repo "magit/with-editor"))
;; Ensure Elpaca processes current queue so Magit sees recent transient/with-editor
(elpaca-wait)

(use-package magit
  :commands (magit-status)
  :after (transient with-editor)
  :init
  (global-set-key (kbd "C-c g") #'magit-status))

;;; vc/magit.el ends here
