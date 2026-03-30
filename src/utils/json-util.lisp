;;;; src/utils/json-util.lisp - JSON utilities

(in-package #:cl-claude)

(defun json-to-alist (json)
  "Convert JSON object to association list"
  (if (hash-table-p json)
      (let ((alist '()))
        (maphash (lambda (k v)
                   (push (cons (if (stringp k) k (string k))
                               (json-to-alist v))
                         alist))
                 json)
        (nreverse alist))
      (if (vectorp json)
          (map 'list #'json-to-alist json)
          json)))

(defun alist-to-json (alist)
  "Convert association list to JSON object"
  (let ((ht (make-hash-table :test 'equal)))
    (dolist (pair alist)
      (setf (gethash (car pair) ht)
            (if (listp (cdr pair))
                (if (and (consp (cdr pair))
                         (stringp (caar (cdr pair))))
                    (alist-to-json (cdr pair))
                    (if (vectorp (cdr pair))
                        (map 'vector #'alist-to-json (cdr pair))
                        (cdr pair)))
                (cdr pair))))
    ht))

(defun get-json-value (key obj &optional (default nil))
  "Get a value from a JSON object (hash table or alist)"
  (cond
    ((hash-table-p obj)
     (let ((val (gethash key obj)))
       (if val val
           (gethash (coerce key 'string) obj default))))
    ((assoc key obj :test 'string=)
     (cdr (assoc key obj :test 'string=)))
    (t default)))

(defun make-json-object (&rest pairs)
  "Create a JSON hash table from key-value pairs"
  (let ((ht (make-hash-table :test 'equal)))
    (loop for (k v) on pairs by #'cddr
          do (setf (gethash k ht) v))
    ht))
