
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

(defun tindex ()
  (interactive)
  (let ((extensions (seq-reduce (lambda (exts ext) (cons "-e" (cons ext exts))) tsearch-extensions '()))
        (index (if (not (string= tsearch-index-path "")) (concat " -o " tsearch-index-path) "") )
        )
    (apply #'start-process "tindex" "*tindex*" (concat tsearch-bin-path "/tindex")
           "-v"
           "-t" (number-to-string tsearch-indexing-thread-count)
           "-o" tsearch-index-path
           (append extensions
                   (list "-o" "/home/david/hacking/tsearch/.tindex") 
                   (ide-data-file-paths)))
    (switch-to-buffer "*tindex*")))

(defun tservice (cmd)
  (interactive (list (completing-read "tservice: " '(start kill) nil t "" 'tservice-history)))
  (cond ((string= cmd "start") (start-process "tservice" "*tservice*" (concat tsearch-bin-path "/tservice")
                                              "-v"
                                              "-f" (expand-file-name tsearch-index-path)))
        ((string= cmd "kill") (start-process "tservice" "*tservice*" (concat tsearch-bin-path "/tservice")
                                             "-v"
                                             "-k"))
        (t (error "invalid tservice command: " cmd)))
  (switch-to-buffer "*tservice*"))

(defun tsearch (search case-sensitive?)
  (interactive (list (read-string "search query: " "" 'tsearch-history "" nil)
                     (y-or-n-p "case sensitive? ")))
  (let ((case (if case-sensitive? "" "-i ")))
    (grep (concat tsearch-bin-path "/tsearch -s -v " case search))))

(require 'ide)
(provide 'tsearch)
