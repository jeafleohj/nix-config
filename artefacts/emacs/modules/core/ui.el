;;; core/ui.el --- Core UI, defaults, dired, which-key -*- lexical-binding: t; -*-

;; Basic UI
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(setq inhibit-startup-screen t
      ring-bell-function #'ignore
      display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)
(column-number-mode 1)
(save-place-mode 1)
(setq-default indent-tabs-mode nil)

;; Which-key for discoverability
(use-package which-key
  :config (which-key-mode 1))

(defun my/set-modus-theme-based-on-time ()
  "Load a Modus theme depending on the current hour."
  (interactive)
  (let* ((hour (string-to-number (format-time-string "%H")))
         (theme (if (and (>= hour 7) (< hour 19))
                    'modus-operandi
                  'modus-vivendi)))
    (load-theme theme t)))

(my/set-modus-theme-based-on-time)

;; Backups & autosaves to XDG cache
(setq backup-directory-alist `((".*" . ,(expand-file-name "~/.cache/emacs/backups/")))
      auto-save-file-name-transforms `((".*" ,(expand-file-name "~/.cache/emacs/auto-saves/") t)))
(make-directory (expand-file-name "~/.cache/emacs/backups/") t)
(make-directory (expand-file-name "~/.cache/emacs/auto-saves/") t)

;; Dired: prefer GNU ls (gls) if available, else degrade gracefully
(let ((gls (executable-find "gls"))
      (ls  (executable-find "ls")))
  (cond
   (gls (setq insert-directory-program gls
              dired-use-ls-dired t))
   (ls  (setq insert-directory-program ls
              dired-use-ls-dired (eq 0 (call-process ls nil nil nil "--dired"))))))

;;; core/ui.el ends here
