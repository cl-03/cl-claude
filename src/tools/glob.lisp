;;;; src/tools/glob.lisp - File glob search tool

(in-package #:cl-claude)

(defun init-glob-tool ()
  "Initialize the Glob tool"
  (register-tool
   "Glob"
   (lambda (input)
     (let ((pattern (gethash "pattern" input)))
       (when pattern
         (glob-files pattern))))
   :description "Search for files matching a glob pattern"
   :schema
   (make-hash-table :test 'equal
                    "type" "object"
                    "properties"
                    (make-hash-table :test 'equal
                                     "pattern"
                                     (make-hash-table :test 'equal
                                                      "type" "string"
                                                      "description" "The glob pattern to match"))
                    "required" #("pattern"))))

(defun glob-files (pattern &optional (directory (uiop:getcwd)))
  "Search for files matching a glob pattern"
  (handler-case
      (let ((pathnames
             (cl-fad:directory-tree
              (pathname directory)
              :pathname-filter
              (lambda (p)
                (match-glob pattern (file-namestring p))))))
        (if pathnames
            (format nil "~{~A~%~}"
                    (mapcar (lambda (p) (namestring p)) pathnames))
            "No files found"))
    (error (e)
      (format nil "Error searching files: ~A" (princ-to-string e)))))

(defun match-glob (pattern filename)
  "Match a filename against a glob pattern"
  (let ((regex (glob-to-regex pattern)))
    (when regex
      (cl-ppcre:scan regex filename))))

(defun glob-to-regex (glob)
  "Convert a glob pattern to a regex string"
  (when glob
    (let ((regex ""))
      (loop for i from 0 below (length glob)
            for char = (char glob i)
            do (cond
                 ((char= char #\*)
                  (setf regex (concatenate 'string regex ".*")))
                 ((char= char #\?)
                  (setf regex (concatenate 'string regex ".")))
                 ((char= char #\.)
                  (setf regex (concatenate 'string regex "\\.")))
                 ((char= char #\\)
                  (setf regex (concatenate 'string regex "\\")))
                 (t
                  (setf regex (concatenate 'string regex (string char)))))
            finally (return (concatenate 'string "^" regex "$"))))))

;; Fallback implementation using simple pattern matching
(defun glob-files-simple (pattern &optional (directory (uiop:getcwd)))
  "Simple glob implementation without external dependencies"
  (handler-case
      (let ((files '())
            (dir (pathname directory)))
        (when (probe-file dir)
          (dolist (file (directory (merge-pathnames (make-pathname :name :wild :type :wild) dir)))
            (let ((filename (file-namestring file)))
              (when (match-glob-simple pattern filename)
                (push (namestring file) files)))))
        (if files
            (format nil "~{~A~%~}" (nreverse files))
            "No files found"))
    (error (e)
      (format nil "Error searching files: ~A" (princ-to-string e)))))

(defun match-glob-simple (pattern filename)
  "Simple glob pattern matching"
  (labels ((match-p (p s)
             (cond
               ((and (null p) (null s)) t)
               ((null p) nil)
               ((null s)
                (if (char= (car p) #\*)
                    (match-p (cdr p) nil)
                    nil))
               ((char= (car p) #\*)
                (or (match-p (cdr p) s)
                    (match-p p (cdr s))))
               ((or (char= (car p) (car s))
                    (char= (car p) #\?))
                (match-p (cdr p) (cdr s)))
               (t nil))))
    (match-p (coerce pattern 'list) (coerce filename 'list))))
