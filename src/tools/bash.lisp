;;;; src/tools/bash.lisp - Bash command execution tool

(in-package #:cl-claude)

(defun init-bash-tool ()
  "Initialize the Bash tool"
  (register-tool
   "Bash"
   (lambda (input)
     (let ((command (gethash "command" input)))
       (when command
         (execute-bash-command command))))
   :description "Execute a bash command and return its output"
   :schema
   (make-hash-table :test 'equal
                    "type" "object"
                    "properties"
                    (make-hash-table :test 'equal
                                     "command"
                                     (make-hash-table :test 'equal
                                                      "type" "string"
                                                      "description" "The bash command to execute"))
                    "required" #("command"))))

(defun execute-bash-command (command &optional (timeout 120))
  "Execute a bash command and return the output"
  (handler-case
      (let ((output (with-output-to-string (s)
                      (let ((process (uiop:launch-program
                                      command
                                      :output s
                                      :error-output s
                                      :shell t)))
                        (uiop:wait-process process)))))
        (if (stringp output)
            output
            ""))
    (error (e)
      (format nil "Command execution failed: ~A" (princ-to-string e)))))
