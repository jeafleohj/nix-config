;;; init.el --- Minimal vanilla config with Elpaca, evil, magit, org -*- lexical-binding: t; -*-

;;;; Paths & custom file (avoid writing into repo)
;; Keep config under XDG (~/.config/emacs), but direct writes to XDG state/data
(setq user-emacs-directory (expand-file-name "emacs/" (or (getenv "XDG_CONFIG_HOME") (expand-file-name "~/.config/"))))
(let* ((state-dir (expand-file-name "~/.local/state/emacs/"))
       (data-dir  (expand-file-name "~/.local/share/emacs/"))
       (custom-file-path (expand-file-name "custom.el" state-dir)))
  (make-directory state-dir t)
  (make-directory data-dir t)
  (setq custom-file custom-file-path)
  (when (file-exists-p custom-file)
    (load custom-file 'noerror 'nomessage)))

(setq display-line-numbers-width-start t)

;; Redirect writable state out of ~/.config/emacs (read-only via Nix)
(let* ((state-dir (expand-file-name "~/.local/state/emacs/"))
       (data-dir  (expand-file-name "~/.local/share/emacs/")))
  (setq eshell-directory-name (expand-file-name "eshell/" state-dir))
  (make-directory eshell-directory-name t)
  (setq save-place-file (expand-file-name "places" state-dir))
  (setq recentf-save-file (expand-file-name "recentf" state-dir))
  (setq bookmark-default-file (expand-file-name "bookmarks" data-dir))
  (setq tramp-persistency-file-name (expand-file-name "tramp" state-dir))
  (setq url-history-file (expand-file-name "url-history" state-dir))
  (setq project-list-file (expand-file-name "projects" state-dir))
  ;; Transient (used by Magit)
  (with-eval-after-load 'transient
    (let ((td (expand-file-name "transient/" state-dir)))
      (make-directory td t)
      (setq transient-history-file (expand-file-name "history.el" td)
            transient-levels-file (expand-file-name "levels.el" td)
            transient-values-file (expand-file-name "values.el" td)))))

;;;; Bootstrap Elpaca (async package manager)
;; Based on upstream docs (v0.12), adapted to use XDG data for clones/builds.
(defvar elpaca-installer-version 0.12)

(defvar elpaca-directory (expand-file-name "~/.local/share/emacs/elpaca"))
(defvar elpaca-builds-directory (expand-file-name "builds/" elpaca-directory))
(defvar elpaca-sources-directory (expand-file-name "sources/" elpaca-directory))
(defvar elpaca-order '(elpaca :repo "https://github.com/progfolio/elpaca.git"
                              :ref nil :depth 1 :inherit ignore
                              :files (:defaults "elpaca-test.el" (:exclude "extensions"))
                              :build (:not elpaca-activate)))
(let* ((repo  (expand-file-name "elpaca/" elpaca-sources-directory))
       (build (expand-file-name "elpaca/" elpaca-builds-directory))
       (order (cdr elpaca-order))
       (default-directory repo))
  (add-to-list 'load-path (if (file-exists-p build) build repo))
  (unless (file-exists-p repo)
    (make-directory repo t)
    (when (<= emacs-major-version 28) (require 'subr-x))
    (condition-case-unless-debug err
        (if-let* ((buffer (pop-to-buffer-same-window "*elpaca-bootstrap*"))
                  ((zerop (apply #'call-process `("git" nil ,buffer t "clone"
                                                  ,@(when-let* ((depth (plist-get order :depth)))
                                                      (list (format "--depth=%d" depth) "--no-single-branch"))
                                                  ,(plist-get order :repo) ,repo))))
                  ((zerop (call-process "git" nil buffer t "checkout"
                                        (or (plist-get order :ref) "--"))))
                  (emacs (concat invocation-directory invocation-name))
                  ((zerop (call-process emacs nil buffer nil "-Q" "-L" "." "--batch"
                                        "--eval" "(byte-recompile-directory \".\" 0 'force)")))
                  ((require 'elpaca))
                  ((elpaca-generate-autoloads "elpaca" repo)))
            (progn (message "%s" (buffer-string)) (kill-buffer buffer))
          (error "%s" (with-current-buffer buffer (buffer-string))))
      ((error) (warn "%s" err) (delete-directory repo 'recursive))))
  (unless (require 'elpaca-autoloads nil t)
    (require 'elpaca)
    (elpaca-generate-autoloads "elpaca" repo)
    (let ((load-source-file-function nil)) (load "./elpaca-autoloads"))))
(add-hook 'after-init-hook #'elpaca-process-queues)
(elpaca `(,@elpaca-order))

;; Integrate use-package with Elpaca
(elpaca elpaca-use-package
  (elpaca-use-package-mode 1)
  (setq elpaca-use-package-by-default t))

;;;; Basic UI
; (menu-bar-mode -1)
; (tool-bar-mode -1)
; (scroll-bar-mode -1)
(setq inhibit-startup-screen t
      ring-bell-function #'ignore)
(global-display-line-numbers-mode 1)

;;;; macOS: import PATH and a few env vars for GUI Emacs
(when (memq system-type '(darwin))
  (use-package exec-path-from-shell
    :ensure t
    :init (setq exec-path-from-shell-variables '("PATH" "MANPATH" "SSH_AUTH_SOCK" "TREE_SITTER_GRAMMARS_DIR"))
    :config (exec-path-from-shell-initialize)))

;;;; Useful defaults
(save-place-mode 1)
(column-number-mode 1)
(setq backup-directory-alist `((".*" . ,(expand-file-name "~/.cache/emacs/backups/")))
      auto-save-file-name-transforms `((".*" ,(expand-file-name "~/.cache/emacs/auto-saves/") t)))
(make-directory (expand-file-name "~/.cache/emacs/backups/") t)
(make-directory (expand-file-name "~/.cache/emacs/auto-saves/") t)


;;;; Load modular config from ~/.config/emacs/modules subfolders
(let* ((modules-root (expand-file-name "modules/" user-emacs-directory))
       (order '("core" "editor" "vc" "org" "language" "tools")))
  (message "[init] Modules root: %s" modules-root)
  (dolist (dir order)
    (let ((path (expand-file-name (concat dir "/") modules-root)))
      (if (file-directory-p path)
          (progn
            (message "[init] Entering %s" path)
            (dolist (f (sort (directory-files path t "\\.el$") #'string<))
              (message "[init] Loading %s" f)
              (load f nil 'nomessage)))
        (message "[init] Skipping missing dir: %s" path)))))

;;;; Garbage-collect back to normal post init
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 64 1024 1024)
                  gc-cons-percentage 0.1)))

;;; init.el ends here
