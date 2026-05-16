;;; early-init.el --- Early initialization -*- lexical-binding: t; -*-

;; Disable package.el in favor of external package manager (Elpaca)
(setq package-enable-at-startup nil)

;; Use a writable ELN cache outside of the read-only Nix store / XDG config
(let* ((state-dir (expand-file-name "~/.local/state/emacs/"))
       (eln-dir (expand-file-name "eln/" state-dir)))
  (make-directory state-dir t)
  (make-directory eln-dir t)
  (when (boundp 'native-comp-eln-load-path)
    (setq native-comp-eln-load-path (list eln-dir))))
;
;; Modest startup speedups
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6
      frame-inhibit-implied-resize t
      inhibit-compacting-font-caches t)
;
; ;; UI cleanliness early
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)


(setq inhibit-startup-screen t
      ring-bell-function #'ignore)

(global-display-line-numbers-mode 1)

;;;; Garbage-collect back to normal post init
;; (add-hook 'emacs-startup-hook
;;           (lambda ()
;;             (setq gc-cons-threshold (* 64 1024 1024)
;;                   gc-cons-percentage 0.1)))


;;;; Useful defaults
(save-place-mode 1)
(column-number-mode 1)
(setq backup-directory-alist `((".*" . ,(expand-file-name "~/.cache/emacs/backups/")))
      auto-save-file-name-transforms `((".*" ,(expand-file-name "~/.cache/emacs/auto-saves/") t)))
(make-directory (expand-file-name "~/.cache/emacs/backups/") t)
(make-directory (expand-file-name "~/.cache/emacs/auto-saves/") t)

;;; early-init.el ends here
