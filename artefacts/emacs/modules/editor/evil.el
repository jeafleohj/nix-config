;;; editor/evil.el --- Evil + evil-collection -*- lexical-binding: t; -*-

(use-package evil
  :ensure (:wait t)
  :demand t
  :init
  (setq evil-want-keybinding nil
        evil-want-C-u-scroll t
        evil-undo-system 'undo-redo)
  :config
  (evil-mode 1))

(use-package evil-collection
  :ensure (:wait t)
  :demand t
  :after evil
  :custom
  (evil-collection-setup-minibuffer t)
  :config
  (add-hook 'transient-setup-hook #'evil-normalize-keymaps)
  (evil-collection-init))

;;; editor/evil.el ends here

(global-auto-revert-mode 1)

(use-package vertico
  :ensure (:wait t)
  :demand t
  :config
  (vertico-mode))
