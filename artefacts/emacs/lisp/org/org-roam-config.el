;;; org-roam-config.el ---                                  -*- lexical-binding: t; -*-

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

(use-package org-roam
  :ensure (:wait t)
  :after (org magit-section)
  :init
  (setq org-roam-directory org-directory)
  (make-directory org-roam-directory t)
  (let* ((state (expand-file-name "~/.local/state/org-roam/")))
    (make-directory state t)
    (setq org-roam-db-location (expand-file-name "org-roam.db" state)))
  (when (and (fboundp 'sqlite-available-p)
             (sqlite-available-p))
    (setq org-roam-db-connector 'sqlite-builtin))
  :config
  (unless noninteractive
    (org-roam-db-autosync-mode 1))
  (setq org-roam-capture-templates
        '(("d" "default" plain "%?"
           :if-new (file+head "%<%Y%m%d%H%M%S>-${slug}.org" "#+title: ${title}\n\n")
           :unnarrowed t)
          ("e" "encrypted" plain "%?"
            :target (file+head "%<%Y%m%d%H%M%S>-${slug}.org.gpg"
                               "# -*- mode: org; epa-file-encrypt-to: (\"leohjaf@gmail.com\") -*-\n#+title: ${title}\n\n"))
          ("w" "work" plain "%?"
                     :if-new (file+head "work/%<%Y%m%d%H%M%S>-${slug}.org" "#+title: ${title}\n\n")
                     :unnarrowed t))))

(with-eval-after-load 'general
  (when (fboundp 'my/leader)
    (my/leader
      "n"  '(:ignore t :which-key "notes")
      "nf" '(org-roam-node-find :which-key "find node")
      "ni" '(org-roam-node-insert :which-key "insert link")
      "nc" '(org-roam-capture :which-key "capture")
      "nl" '(org-roam-buffer-toggle :which-key "backlinks"))))

(provide 'org-roam-config)
;;; org-roam-config.el ends here
