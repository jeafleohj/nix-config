;;; tools-git.el --- Git tooling -*- lexical-binding: t; -*-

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

;; Magit is loaded after org-roam-config has activated a recent Transient and
;; magit-section. That avoids Emacs falling back to its older built-in
;; Transient during startup.

;;; Code:

(use-package with-editor
  :ensure (:wait t))

(use-package magit
  :ensure (:wait t)
  :after (transient with-editor magit-section)
  :commands (magit-status)
  :bind ("C-c g" . magit-status))

(provide 'tools-git)
;;; tools-git.el ends here
