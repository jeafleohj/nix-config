;;; tools/eglot.el --- Eglot (built-in LSP client) -*- lexical-binding: t; -*-

;; Eglot is built into Emacs 29+. Use it instead of lsp-mode.
(use-package eglot
  :ensure nil
  :commands (eglot eglot-ensure)
  :init
  (setq read-process-output-max (* 3 1024 1024))
  :hook
  ((typescript-ts-mode tsx-ts-mode js-ts-mode json-ts-mode
    lua-mode lua-ts-mode
    css-ts-mode html-ts-mode
    python-ts-mode
    c-ts-mode c++-ts-mode)
   . eglot-ensure)
  :config
  (my/leader
    "l"  '(:ignore t :which-key "mode/local")
    "lr" '(eglot-rename :which-key "find file")
    "li" '(eglot-find-implementation :which-key "find file")
    "lt" '(eglot-find-typeDefinition :which-key "find file")
    "la" '(eglot-code-actions :which-key "save file")

    )
  ;; Server mappings/overrides (adjust as needed)
  ; (add-to-list 'eglot-server-programs
  ;              '((typescript-ts-mode tsx-ts-mode)
  ;                . ("typescript-language-server" "--stdio")))
  (add-to-list 'eglot-server-programs
               '(lua-ts-mode . ("lua-language-server")))
  ;; Optional: format on save via Eglot
  ;; (add-hook 'eglot-managed-mode-hook
  ;;           (lambda () (add-hook 'before-save-hook #'eglot-format-buffer -10 t)))
  )

;;; tools/eglot.el ends here

