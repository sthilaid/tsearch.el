;; -*- lexical-binding: t; -*-

(defcustom tsearch-bin-path ""
  "path to binary folder containing the tsearch, tindex and tservice binaries"
  :type 'string
  :group 'tsearch)

(defcustom tsearch-index-path ".tsearch"
  "desired path to the index "
  :type 'string
  :group 'tsearch)

(defcustom tsearch-extensions '()
  "list of extension to be indexed, like '(\".cpp\" \".h\"). "
  :type 'list
  :group 'tsearch)

(defcustom tsearch-indexing-thread-count 0
  "Number of threads used during indexation"
  :type 'integer
  :group 'tsearch)

(defun tsearch--bin (name)
  (expand-file-name (if (eq system-type 'windows-nt) (concat name ".exe") name)
                    tsearch-bin-path))

(defun tindex (verbose?)
  (interactive (list (y-or-n-p "verbose?")))
  (let ((extensions (seq-reduce (lambda (exts ext) (cons "-e" (cons ext exts))) tsearch-extensions '()))
        (temp-file-list (expand-file-name "tindex-files" temporary-file-directory)))

    (let ((coding-system-for-write 'utf-8-unix))
     (with-temp-file temp-file-list
       (dolist (s (ide-data-file-paths)) (insert s "\n"))))
    
    (apply #'start-process "tindex" "*tindex*" (tsearch--bin "tindex")
           (if verbose? "-v" "") ;; todo fix no verbose...
           "-t" (number-to-string tsearch-indexing-thread-count)
           "-o" tsearch-index-path
           "-l" temp-file-list
           "-o" tsearch-index-path
           extensions)
    (switch-to-buffer "*tindex*")))

(defun tservice (cmd)
  (interactive (list (completing-read "tservice: " '(start kill) nil t "" 'tservice-history)))
  (cond ((string= cmd "start") (start-process "tservice" "*tservice*" (tsearch--bin "tservice")
                                              "-v"
                                              "-f" (expand-file-name tsearch-index-path)))
        ((string= cmd "kill") (start-process "tservice" "*tservice*" (tsearch--bin "tservice")
                                             "-v"
                                             "-k"))
        (t (error "invalid tservice command: " cmd)))
  (switch-to-buffer "*tservice*"))

(defun tsearch (search case-sensitive?)
  (interactive (list (read-string "search query: " "" 'tsearch-history "" nil)
                     (y-or-n-p "case sensitive? ")))
  (let ((case (if case-sensitive? "" "-i ")))
    (grep (concat (tsearch--bin "tsearch") " -s -v " case search))))

(require 'ide)
(provide 'tsearch)
