;;; core-keybinds.el ---                             -*- lexical-binding: t; -*-

;; Copyright (C) 2026  Jhony

;; Author: Jhony <jhony@jeaf-mbp.local>
;; Keywords: 

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; 

;;; Code:

(use-package general
  :ensure (:wait t)
  :demand t
  :after evil
  :config
  ;; Integration with evil
  (general-evil-setup t)

  (general-create-definer my/leader
    :states '(normal visual insert emacs)
    :keymaps 'override
    :prefix "SPC"
    :non-normal-prefix "C-SPC")

  (general-create-definer my/local-leader
    :states '(normal visual insert emacs)
    :prefix "SPC m"
    :non-normal-prefix "C-SPC m")

  (my/leader
      "m"  '(:ignore t :which-key "mode/local"))

  (my/leader
      "f"  '(:ignore t :which-key "files")
      "ff" '(find-file :which-key "find file")
      "fs" '(save-buffer :which-key "save file")
      "b"  '(:ignore t :which-key "buffers")
      "bb" '(switch-to-buffer :which-key "switch buffer")
      "bk" '(kill-current-buffer :which-key "kill buffer")
      "t"  '(:ignore t :which-key "toggle")
      "tl" '(display-line-numbers-mode :which-key "line numbers"))

  ;; config window
  (my/leader
      "w"  '(:ignore t :which-key "windows")
      "wv" '(evil-window-vsplit :which-key "Split window vertically")
      "wh" '(evil-window-split :which-key "Split window horizontally")
      "w=" '(balance-windows :which-key "Split window horizontally")
      "wx" '(delete-window :which-key "Close current split")
      "wH" '(evil-window-move-far-left :which-key "Move window to far left")
      "wJ" '(evil-window-move-very-bottom :which-key "Move window to far bottom")
      "wK" '(evil-window-move-very-top :which-key "Move window to far top")
      "wL" '(evil-window-move-far-right :which-key "Move window to far right"))

  (with-eval-after-load 'org
    (my/leader
      :keymaps 'org-mode-map
      "c"  '(org-babel-execute-src-block :which-key "execute block")
      "aa" '(org-agenda :which-key "agenda")
      "ac" '(org-capture :which-key "capture")
      "jn" '(org-next-visible-heading :which-key "next heading")
      "jp" '(org-previous-visible-heading :which-key "previous heading"))

    (my/local-leader
      :keymaps 'org-mode-map
      "," '(org-insert-structure-template :which-key "insert block")
      "t" '(org-todo :which-key "todo state")
      "p" '(org-priority :which-key "priority")
      "s" '(org-schedule :which-key "schedule")
      "e" '(org-edit-special :which-key "edit block")
      "k" '(org-babel-remove-result :which-key "clear result")
      "r" '(org-reveal :which-key "reveal")
      "u" '(org-up-element :which-key "up element")
      "q" '(org-edit-src-exit :which-key "finish edit")))

  (with-eval-after-load 'org-src
    (my/local-leader
      :keymaps '(org-src-mode-map org-src-edit-mode-map)
      "e" '(org-edit-special :which-key "edit block")
      "k" '(org-babel-remove-result :which-key "clear result")
      "q" '(org-edit-src-exit :which-key "finish edit"))))


(provide 'core-keybinds)
;;; core-keybinds.el ends here
