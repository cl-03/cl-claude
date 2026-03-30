;;;; src/tools/read.lisp - File read tool

(in-package #:cl-claude)

(defun init-read-tool ()
  "Initialize the Read tool"
  (register-tool
   "Read"
   (lambda (input)
     (let ((file-path (gethash "file_path" input)))
       (when file-path
         (read-file file-path))))
   :description "Read the contents of a file"
   :schema
   (make-hash-table :test 'equal
                    "type" "object"
                    "properties"
                    (make-hash-table :test 'equal
                                     "file_path"
                                     (make-hash-table :test 'equal
                                                      "type" "string"
                                                      "description" "The path to the file to read"))
                    "required" #("file_path"))))

(defun read-file (file-path &key (limit 2000) (offset 0))
  "Read a file with optional limit and offset"
  (handler-case
      (let ((path (namestring (pathname file-path))))
        (if (probe-file path)
            (with-open-file (in path :direction :input)
              (let* ((all-lines (loop for line = (read-line in nil nil)
                                      while line
                                      collect line))
                     (total-lines (length all-lines))
                     (start offset)
                     (end (min (+ offset limit) total-lines)))
                (if (> offset 0)
                    (format nil "[Lines ~A-~A of ~A]~%~{~A~%~}"
                            (1+ start) end total-lines
                            (subseq all-lines start end))
                    (format nil "~{~A~%~}"
                            (subseq all-lines 0 (min limit total-lines))))))
            (format nil "Error: File not found: ~A" path)))
    (error (e)
      (format nil "Error reading file: ~A" (princ-to-string e)))))

(defun read-file-safe (file-path)
  "Safely read a file, returning nil on error"
  (handler-case
      (with-open-file (in (namestring (pathname file-path))
                          :direction :input)
        (let ((content (make-string (file-length in))))
          (read-sequence content in)
          content))
    (error () nil)))
