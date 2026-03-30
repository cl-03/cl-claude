;;;; src/tools/grep.lisp - File grep search tool

(in-package #:cl-claude)

(defun init-grep-tool ()
  "Initialize the Grep tool"
  (register-tool
   "Grep"
   (lambda (input)
     (let ((pattern (gethash "pattern" input))
           (file-path (gethash "file_path" input nil)))
       (cond
         ((and pattern file-path)
          (grep-file pattern file-path))
         (pattern
          (grep-recursively pattern))))))
   :description "Search for a pattern in files"
   :schema
   (make-hash-table :test 'equal
                    "type" "object"
                    "properties"
                    (make-hash-table :test 'equal
                                     "pattern"
                                     (make-hash-table :test 'equal
                                                      "type" "string"
                                                      "description" "The regular expression pattern to search for"))
                    (make-hash-table :test 'equal
                                     "file_path"
                                     (make-hash-table :test 'equal
                                                      "type" "string"
                                                      "description" "Optional file path to search in")))))

(defun grep-file (pattern file-path &key (case-insensitive nil) (context 0))
  "Search for a pattern in a file"
  (handler-case
      (let ((path (namestring (pathname file-path))))
        (if (probe-file path)
            (with-open-file (in path :direction :input)
              (let ((matches '())
                    (line-num 0))
                (loop for line = (read-line in nil nil)
                      while line
                      do (incf line-num)
                         (when (or (and case-insensitive
                                        (search pattern line :test #'char-equal))
                                   (search pattern line))
                           (push (format nil "~A:~A" line-num line) matches)))
                (if matches
                    (format nil "~{~A~%~}" (nreverse matches))
                    "No matches found")))
            (format nil "Error: File not found: ~A" path)))
    (error (e)
      (format nil "Error searching file: ~A" (princ-to-string e)))))

(defun grep-recursively (pattern &optional (directory (uiop:getcwd)))
  "Search for a pattern recursively in all files"
  (handler-case
      (let ((results '())
            (dir (pathname directory)))
        (when (probe-file dir)
          (dolist (file (get-all-files dir))
            (let ((matches (grep-file pattern file)))
              (when (and (stringp matches)
                         (not (search "Error" matches))
                         (not (search "No matches" matches)))
                (push (format nil "~A:~%~A" file matches) results)))))
        (if results
            (format nil "~{~A~%~}" (nreverse results))
            "No matches found"))
    (error (e)
      (format nil "Error searching files: ~A" (princ-to-string e)))))

(defun get-all-files (directory)
  "Get all files in a directory recursively"
  (let ((files '()))
    (labels ((walk (dir)
               (when (probe-file dir)
                 (dolist (item (directory (merge-pathnames (make-pathname :name :wild :type :wild) dir)))
                   (if (directory-pathname-p item)
                       (walk item)
                       (push (namestring item) files))))))
      (walk directory))
    (nreverse files)))

(defun grep-with-context (pattern file-path &optional (context 2))
  "Search for a pattern with context lines"
  (handler-case
      (let ((path (namestring (pathname file-path))))
        (if (probe-file path)
            (with-open-file (in path :direction :input)
              (let ((all-lines (loop for line = (read-line in nil nil)
                                     while line
                                     collect line))
                    (matches '()))
                (loop for i from 0 below (length all-lines)
                      for line = (nth i all-lines)
                      when (search pattern line)
                        do (let ((start (max 0 (- i context)))
                                 (end (min (length all-lines) (+ i context 1))))
                             (push (format nil "Line ~A:~{~%~A~}"
                                           (1+ i)
                                           (loop for j from start below end
                                                 collect (format nil "  ~A: ~A"
                                                                 (1+ j)
                                                                 (nth j all-lines))))
                                   matches)))
                (if matches
                    (format nil "~{~A~%~%~}" (nreverse matches))
                    "No matches found")))
            (format nil "Error: File not found: ~A" path)))
    (error (e)
      (format nil "Error searching file: ~A" (princ-to-string e)))))
