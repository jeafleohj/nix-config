;;; core/ui.el --- Core UI, defaults, dired, which-key -*- lexical-binding: t; -*-

;; Which-key for discoverability
(use-package which-key
  :config (which-key-mode 1))

(use-package vertico
  :ensure (:wait t)
  :demand t
  :init
  (vertico-mode))
;
;; Completion UI
(use-package corfu
  :ensure (:wait t)
  :demand t
  :init
  ;; Make TAB try completion when already indented
  (setq tab-always-indent 'complete
        completion-cycle-threshold 3)
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0)
  (corfu-auto-prefix 1)
  (corfu-preview-current nil)
  (corfu-quit-no-match 'separator)
  :config
  (global-corfu-mode 1))

;; Fuzzy-ish matching
(use-package orderless
  :ensure (:wait t)
  :demand t
  :config
  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides '((file (styles basic partial-completion)))))

;; Extra CAPFs (fallbacks next to Eglot/major-mode CAPFs)
(use-package cape
  :init
  (defun my/capf-setup ()
    ;; Lower priority than LSP/major-mode caps by appending
    (add-hook 'completion-at-point-functions #'cape-file 50 t)
    (add-hook 'completion-at-point-functions #'cape-dabbrev 60 t)
    (add-hook 'completion-at-point-functions #'cape-keyword 70 t))
  :hook
  ((prog-mode . my/capf-setup)
   (text-mode . my/capf-setup)
   (conf-mode . my/capf-setup)))

;; Basic UI
; (menu-bar-mode -1)
; (tool-bar-mode -1)
; (scroll-bar-mode -1)
(setq inhibit-startup-screen t
      ring-bell-function #'ignore
      display-line-numbers-type 'relative)

(global-display-line-numbers-mode 1)
(column-number-mode 1)
(save-place-mode 1)
(setq-default indent-tabs-mode nil)


; ;; Backups & autosaves to XDG cache
; (setq backup-directory-alist `((".*" . ,(expand-file-name "~/.cache/emacs/backups/")))
;       auto-save-file-name-transforms `((".*" ,(expand-file-name "~/.cache/emacs/auto-saves/") t)))
; (make-directory (expand-file-name "~/.cache/emacs/backups/") t)
; (make-directory (expand-file-name "~/.cache/emacs/auto-saves/") t)
;
; ;; Dired: prefer GNU ls (gls) if available, else degrade gracefully
; (let ((gls (executable-find "gls"))
;       (ls  (executable-find "ls")))
;   (cond
;    (gls (setq insert-directory-program gls
;               dired-use-ls-dired t))
;    (ls  (setq insert-directory-program ls
;               dired-use-ls-dired (eq 0 (call-process ls nil nil nil "--dired"))))))

(provide 'core-ui)

;;; core/ui.el ends here
