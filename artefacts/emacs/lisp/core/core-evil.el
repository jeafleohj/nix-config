;;; core-evil.el ---                                 -*- lexical-binding: t; -*-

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

;; Some evil-collection mode files can be newer than the compiled core file in
;; Elpaca builds. Define the option early so REPL integrations load cleanly.
(defvar evil-collection-repl-submit-state 'normal)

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
  :init
  (setq evil-collection-setup-minibuffer t
        evil-collection-repl-submit-state 'normal)
  :config
  (add-hook 'transient-setup-hook #'evil-normalize-keymaps)
  (evil-collection-init))

(provide 'core-evil)
;;; core-evil.el ends here
