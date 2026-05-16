;;; ui-theme.el ---                                  -*- lexical-binding: t; -*-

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

(defun my/set-modus-theme-based-on-time ()
  "Load a Modus theme depending on the current hour."
  (interactive)
  (let* ((hour (string-to-number (format-time-string "%H")))
         (theme (if (and (>= hour 7) (< hour 19))
                    'modus-operandi
                  'modus-vivendi)))
    (load-theme theme t)))

(my/set-modus-theme-based-on-time)

(provide 'ui-theme)
;;; ui-theme.el ends here
