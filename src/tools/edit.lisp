;;;; src/tools/edit.lisp - File edit tool

(in-package #:cl-claude)

(defun init-edit-tool ()
  "Initialize the Edit tool"
  (register-tool
   "Edit"
   (lambda (input)
     (let ((file-path (gethash "file_path" input))
           (old-string (gethash "old_string" input))
           (new-string (gethash "new_string" input)))
       (when (and file-path old-string new-string)
         (edit-file file-path old-string new-string))))
   :description "Edit a file by replacing old_string with new_string"
   :schema
   (make-hash-table :test 'equal
                    "type" "object"
                    "properties"
                    (make-hash-table :test 'equal
                                     "file_path"
                                     (make-hash-table :test 'equal
                                                      "type" "string"
                                                      "description" "The path to the file to edit"))
                    (make-hash-table :test 'equal
                                     "old_string"
                                     (make-hash-table :test 'equal
                                                      "type" "string"
                                                      "description" "The text to replace"))
                    (make-hash-table :test 'equal
                                     "new_string"
                                     (make-hash-table :test 'equal
                                                      "type" "string"
                                                      "description" "The text to replace it with"))
                    "required" #("file_path" "old_string" "new_string"))))

(defun edit-file (file-path old-string new-string &key (replace-all nil))
  "Edit a file by replacing old-string with new-string"
  (handler-case
      (let ((path (namestring (pathname file-path))))
        (if (probe-file path)
            (let ((content (read-file-safe path)))
              (if content
                  (let* ((count (count-substring content old-string))
                         (new-content (if replace-all
                                          (replace-all-substrings content old-string new-string)
                                          (replace-first-substring content old-string new-string))))
                    (if (> count 0)
                        (progn
                          (write-file-safe path new-content)
                          (format nil "Successfully replaced ~A occurrence(s) in ~A"
                                  count file-path))
                        (format nil "Error: Text not found in file")))
                  "Error: Could not read file"))
            (format nil "Error: File not found: ~A" path)))
    (error (e)
      (format nil "Error editing file: ~A" (princ-to-string e)))))

(defun count-substring (string substring)
  "Count occurrences of substring in string"
  (let ((count 0)
        (start 0))
    (loop for pos = (search substring string :start2 start)
          while pos
          do (incf count)
             (setf start (+ pos (length substring))))
    count))

(defun replace-first-substring (string old new)
  "Replace the first occurrence of old with new in string"
  (let ((pos (search old string)))
    (if pos
        (concatenate 'string
                     (subseq string 0 pos)
                     new
                     (subseq string (+ pos (length old))))
        string)))

(defun replace-all-substrings (string old new)
  "Replace all occurrences of old with new in string"
  (with-output-to-string (out)
    (let ((start 0)
          (old-len (length old)))
      (loop for pos = (search old string :start2 start)
            while pos
            do (write-string (subseq string start pos) out)
               (write-string new out)
               (setf start (+ pos old-len)))
      (write-string (subseq string start) out))))
