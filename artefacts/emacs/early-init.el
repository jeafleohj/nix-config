;;; early-init.el --- Early initialization -*- lexical-binding: t; -*-

;; Disable package.el in favor of external package manager (Elpaca)
(setq package-enable-at-startup nil)

;; Use a writable ELN cache outside of the read-only Nix store / XDG config
(let* ((state-dir (expand-file-name "~/.local/state/emacs/"))
       (eln-dir (expand-file-name "eln/" state-dir)))
  (make-directory eln-dir t)
  (when (boundp 'native-comp-eln-load-path)
    (setq native-comp-eln-load-path (list eln-dir))))

;; Modest startup speedups
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6
      frame-inhibit-implied-resize t
      inhibit-compacting-font-caches t)

;; UI cleanliness early
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

;;; early-init.el ends here
