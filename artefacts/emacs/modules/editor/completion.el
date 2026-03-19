;;; editor/completion.el --- corfu + orderless + cape -*- lexical-binding: t; -*-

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

;;; editor/completion.el ends here
