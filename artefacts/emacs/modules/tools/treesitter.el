;;; tools/treesitter.el --- Treesitter setup -*- lexical-binding: t; -*-

(setq tree-sitter-directory (expand-file-name "~/.local/share/tree-sitter/grammars/"))
(setq treesit-extra-load-path `(,tree-sitter-directory))

; FIX: Treesit doesnt find binaries dylib
; (use-package treesit-auto
;   :ensure (treesit-auto :host github :repo "renzmann/treesit-auto")
;   :init
;   ;; Do not prompt to auto-install; prefer prebuilt grammars from Nix bundle
;   (setq treesit-auto-install nil)
;   ;; Point Emacs to the Nix-provided grammars if available
;   (let* ((base (or (getenv "TREE_SITTER_GRAMMARS_DIR")
;                    (expand-file-name "~/.local/share/tree-sitter/grammars/")))
;          (dirs (when (and base (file-directory-p base))
;                  (directory-files base t "^[^.].*" 'nosort))))
;     (dolist (d dirs)
;       (let ((libdir (expand-file-name "lib" d)))
;         (when (file-directory-p libdir)
;           (add-to-list 'treesit-extra-load-path libdir)))))
;   :config
;   (treesit-auto-add-to-auto-mode-alist)
;   (global-treesit-auto-mode))

;;; tools/treesitter.el ends here
