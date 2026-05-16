;;; init.el --- Minimal config with Elpaca, Evil, Org, and Clojure -*- lexical-binding: t; -*-

;;;; Paths & custom file (avoid writing into repo)
;; Keep config under XDG (~/.config/emacs), but direct writes to XDG state/data
(setq user-emacs-directory (expand-file-name "emacs/" (or (getenv "XDG_CONFIG_HOME") (expand-file-name "~/.config/"))))


(defvar my-emacs-state-directory
  (expand-file-name "~/.local/state/emacs/")
  "Directory used for Emacs state files.

This contains runtime-generated state such as histories,
sessions, caches, auto-generated assets, and temporary
downloaded artifacts.")

(make-directory my-emacs-state-directory t)

(defvar my-emacs-data-directory
  (expand-file-name "~/.local/share/emacs/")
  "Directory used for persistent Emacs data files.

   This contains downloaded binaries, language servers,
Tree-sitter grammars, and other persistent assets managed
outside the Nix store.")

(make-directory my-emacs-data-directory t)

(pcase-dolist (`(,var . ,file) '((auto-save-list-file-prefix  . "auto-save-list/.saves-")
                                 (custom-file                 . "custom.el")
                                 (bookmark-default-file       . "bookmarks")
                                 (project-list-file           . "projects")
                                 (recentf-save-file           . "recentf")
                                 (save-place-file             . "places")
                                 (tramp-persistency-file-name . "tramp")
                                 (url-history-file            . "url-history")))
  (set var (expand-file-name file my-emacs-state-directory)))

(setq auto-save-list-file-prefix
      (expand-file-name "auto-save-list/.saves-" my-emacs-state-directory))

(when (file-exists-p custom-file)
    (load custom-file 'noerror 'nomessage))

;; Transient (used by Magit)
(with-eval-after-load 'transient
    (let ((td (expand-file-name "transient/" my-emacs-state-directory)))
      (make-directory td t)
      (setq transient-history-file (expand-file-name "history.el" td)
            transient-levels-file (expand-file-name "levels.el" td)
            transient-values-file (expand-file-name "values.el" td))))

(let ((default-directory
        (expand-file-name "lisp/" user-emacs-directory)))
  (normal-top-level-add-subdirs-to-load-path))

(require 'core-bootstrap)

;;; macOS: import PATH and a few env vars for GUI Emacs
(when (memq window-system '(mac ns x))
  (use-package exec-path-from-shell
      :ensure t
      :init (setq exec-path-from-shell-variables '("PATH" "MANPATH" "SSH_AUTH_SOCK" "TREE_SITTER_GRAMMARS_DIR"))
      :config (exec-path-from-shell-initialize)))

;; Config file
(load-file (expand-file-name "config.el" user-emacs-directory))

;;; init.el ends here
