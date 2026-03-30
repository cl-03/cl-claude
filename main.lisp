;;;; main.lisp - Main entry point for cl-claude

;; Load ASDF and initialize the system
(asdf:load-system :cl-claude)

(in-package #:cl-claude)

(defun parse-command-line-args ()
  "Parse command line arguments"
  (let* ((args (uiop:command-line-arguments))
         (parsed (parse-cli-args (coerce args 'vector))))
    parsed))

(defun main ()
  "Main entry point"
  (let ((args (parse-command-line-args)))
    (cond
      ((getf args :help)
       (print-usage))
      ((getf args :version)
       (print-version))
      (t
       ;; Initialize tools
       (init-built-in-tools)
       ;; Initialize readline
       (init-readline)
       ;; Run REPL
       (run-repl :interactive t)))))

;; Ensure main is called when loaded
;; For SBCL: sbcl --load main.lisp --eval "(cl-claude::main)"
