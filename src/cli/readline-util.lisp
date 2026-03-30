;;;; src/cli/readline-util.lisp - Input utilities (no external readline dependency)

(in-package #:cl-claude)

;; Simple history management without external readline library
(defvar *input-history* '()
  "Command history for simple input")

(defvar *history-index* 0
  "Current position in history")

(defvar *history-file* nil
  "Path to history file")

(defun init-readline ()
  "Initialize input system (no-op for simple implementation)"
  (setf *history-file*
        (merge-pathnames
         (make-pathname :name ".cl-claude-history" :type "txt")
         (user-homedir-pathname)))
  (load-history))

(defun load-history ()
  "Load command history from file"
  (when (and *history-file*
             (probe-file *history-file*))
    (handler-case
        (with-open-file (in *history-file* :direction :input)
          (loop for line = (read-line in nil nil)
                while line
                do (push line *input-history*)))
      (error () nil))))

(defun save-history ()
  "Save command history to file"
  (when *history-file*
    (handler-case
        (with-open-file (out *history-file*
                             :direction :output
                             :if-exists :supersede
                             :if-does-not-exist :create)
          (dolist (item (nreverse *input-history*))
            (write-line item out)))
      (error () nil))))

(defun simple-readline-prompt (prompt)
  "Read a line with simple prompt support"
  (princ prompt)
  (finish-output)
  (let ((input (read-line)))
    (when (and input (plusp (length input)))
      (push input *input-history*)
      (when (> (length *input-history*) 1000)
        (setf *input-history* (subseq *input-history* 0 1000))))
    input))

