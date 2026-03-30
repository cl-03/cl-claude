;;;; src/tools/write.lisp - File write tool

(in-package #:cl-claude)

(defun init-write-tool ()
  "Initialize the Write tool"
  (register-tool
   "Write"
   (lambda (input)
     (let ((file-path (gethash "file_path" input))
           (content (gethash "content" input)))
       (when (and file-path content)
         (write-file file-path content))))
   :description "Write contents to a file"
   :schema
   (make-hash-table :test 'equal
                    "type" "object"
                    "properties"
                    (make-hash-table :test 'equal
                                     "file_path"
                                     (make-hash-table :test 'equal
                                                      "type" "string"
                                                      "description" "The path to the file to write"))
                    (make-hash-table :test 'equal
                                     "content"
                                     (make-hash-table :test 'equal
                                                      "type" "string"
                                                      "description" "The content to write to the file"))
                    "required" #("file_path" "content"))))

(defun write-file (file-path content)
  "Write content to a file"
  (handler-case
      (progn
        (ensure-directory (directory-namestring file-path))
        (with-open-file (out (namestring (pathname file-path))
                             :direction :output
                             :if-exists :supersede
                             :if-does-not-exist :create)
          (write-string content out))
        (format nil "Successfully wrote to ~A" file-path))
    (error (e)
      (format nil "Error writing file: ~A" (princ-to-string e)))))

(defun write-file-safe (file-path content)
  "Safely write a file, returning nil on error"
  (handler-case
      (progn
        (ensure-directory (directory-namestring file-path))
        (with-open-file (out (namestring (pathname file-path))
                             :direction :output
                             :if-exists :supersede
                             :if-does-not-exist :create)
          (write-string content out))
        t)
    (error () nil)))

(defun ensure-directory (dir-path)
  "Ensure a directory exists, creating it if necessary"
  (when (and dir-path (not (zerop (length dir-path))))
    (let ((dir (pathname dir-path)))
      (unless (probe-file dir)
        (uiop:ensure-directories-exist dir))))
  dir-path)
