;;; language/clojure.el --- Clojure support -*- lexical-binding: t; -*-

(use-package clojure-mode
  :ensure t)

(use-package cider
  :ensure t
  :after clojure-mode
  :config
  (setq cider-preferred-build-tool 'clojure-cli))

(use-package ob-clojure
  :ensure nil
  :after (org cider)
  :config
  (setq org-babel-clojure-backend 'cider))

;;; language/clojure.el ends here
