;;; editor/evil.el --- Evil + evil-collection -*- lexical-binding: t; -*-

(use-package evil
  :init
  (setq evil-want-keybinding nil
        evil-want-C-u-scroll t
        evil-undo-system 'undo-redo)
  :config
  (evil-mode 1))

(use-package evil-collection
  :after evil
  :custom
  (evil-collection-setup-minibuffer t)
  :config
  (add-hook 'transient-setup-hook #'evil-normalize-keymaps)
  (evil-collection-init))

;;; editor/evil.el ends here

(global-auto-revert-mode 1)

(use-package vertico
  :config
  (vertico-mode))
