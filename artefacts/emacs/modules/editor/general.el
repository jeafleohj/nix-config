;;; editor/general.el --- Leader keys via general.el -*- lexical-binding: t; -*-

(use-package general
  :ensure (:wait t)
  :demand t
  :after evil
  :config
  ;; Integración con Evil para estados y keymaps coherentes
  (general-evil-setup t)

  ;; Definers para leader y local leader
  (general-create-definer my/leader
    :states '(normal visual insert emacs)
    :prefix "SPC"
    :non-normal-prefix "C-SPC")

  (general-create-definer my/local-leader
    :states '(normal visual insert emacs)
    :prefix "SPC m"
    :non-normal-prefix "C-SPC m")

  ;; Leader bindings
  (my/leader
    "m"  '(:ignore t :which-key "mode/local")

    ;; Files
    "f"  '(:ignore t :which-key "files")
    "ff" '(find-file :which-key "find file")
    "fs" '(save-buffer :which-key "save file")

    ;; Buffers
    "b"  '(:ignore t :which-key "buffers")
    "bb" '(switch-to-buffer :which-key "switch buffer")
    "bk" '(kill-current-buffer :which-key "kill buffer")

    ;; Screen
    "s"  '(:ignore t :which-key "[s]creen")
    "sv" '(evil-window-vsplit :which-key "Split window vertically")
    "sh" '(evil-window-split :which-key "Split window horizontally")
    "se" '(balance-windows :which-key "Make split equal size")

    ;; Windows
    "w"  '(:ignore t :which-key "windows")
    "w/" '(split-window-right :which-key "vsplit")
    "w-" '(split-window-below :which-key "hsplit")
    "wd" '(delete-window :which-key "delete window")
    "wo" '(delete-other-windows :which-key "only window")

    ;; Git
    "g"  '(:ignore t :which-key "git")
    "gg" '(magit-status :which-key "magit status")

    ;; Toggles
    "t"  '(:ignore t :which-key "toggle")
    "tt" '(modus-themes-toggle :which-key "toggle modus theme")
    "tl" '(display-line-numbers-mode :which-key "line numbers"))

  (with-eval-after-load 'org
    (my/leader
      :keymaps 'org-mode-map
      "c"  '(org-babel-execute-src-block :which-key "execute block")
      "aa" '(org-agenda :which-key "agenda")
      "ac" '(org-capture :which-key "capture")
      "jn" '(org-next-visible-heading :which-key "next heading")
      "jp" '(org-previous-visible-heading :which-key "prev heading"))

    (my/local-leader
      :keymaps 'org-mode-map
      "," '(org-insert-block-template :which-key "insert block")
      "t" '(org-todo :which-key "todo state")
      "p" '(org-priority :which-key "priority")
      "s" '(org-schedule :which-key "schedule")
      "e" '(org-edit-special :which-key "edit block")
      "k" '(org-babel-remove-result :which-key "clear result")
      "r" '(org-reveal :which-key "reveal")
      "u" '(org-up-element :which-key "up element")
      "q" '(org-edit-src-exit :which-key "finish edit")))

  (with-eval-after-load 'org-src
    (my/leader
      :keymaps '(org-src-mode-map org-src-edit-mode-map)
      "m" '(:ignore t :which-key "mode/local"))

    (my/local-leader
      :keymaps '(org-src-mode-map org-src-edit-mode-map)
      "e" '(org-edit-special :which-key "edit block")
      "b" '(org-babel-remove-result :which-key "clear result")
      "q" '(org-edit-src-exit :which-key "finish edit"))))


;;; editor/general.el ends here
