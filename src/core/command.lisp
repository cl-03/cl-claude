;;;; src/core/command.lisp - Command parsing and execution

(in-package #:cl-claude)

(defvar *commands* (make-hash-table :test 'equal)
  "Registry of available commands")

(defstruct command
  "Represents a CLI command"
  (name "" :type string)
  (description "" :type string)
  (handler nil :type function)
  (aliases '() :type list))

(defun register-command (name handler &key description aliases)
  "Register a new command"
  (let ((cmd (make-command
              :name name
              :description (or description "")
              :handler handler
              :aliases (or aliases '()))))
    (setf (gethash name *commands*) cmd)
    (dolist (alias aliases)
      (setf (gethash alias *commands*) cmd))
    cmd))

(defun parse-command (input)
  "Parse a command from user input"
  (when (and (stringp input)
             (>= (length input) 1)
             (char= (char input 0) #\/))
    (let* ((trimmed (string-trim '(#\Space #\Tab #\Newline) input))
           (parts (uiop:split-string trimmed :separator '(#\Space #\Tab)))
           (cmd-name (first parts))
           (args (rest parts)))
      (values cmd-name args))))

(defun execute-command (name args)
  "Execute a command by name"
  (let ((cmd (gethash name *commands*)))
    (if cmd
        (funcall (command-handler cmd) args)
        (values nil (format nil "Unknown command: ~A" name)))))

(defun list-commands ()
  "List all registered commands"
  (let ((result '()))
    (maphash (lambda (k v)
               (unless (member k (command-aliases v) :test 'string=)
                 (push (list (command-name v)
                             (command-description v))
                       result)))
             *commands*)
    (nreverse result)))

;; Built-in commands
(defun init-built-in-commands ()
  "Initialize built-in commands"
  (register-command
   "/help"
   (lambda (args)
     (declare (ignore args))
     (values t (format nil
                       "Available commands:~%~{  ~A - ~A~%~}"
                       (list-commands))))
   :description "Show this help message"
   :aliases '("/h" "/?"))

  (register-command
   "/exit"
   (lambda (args)
     (declare (ignore args))
     (values nil "Exiting..."))
   :description "Exit the application"
   :aliases '("/quit" "/q"))

  (register-command
   "/clear"
   (lambda (args)
     (declare (ignore args))
     (when *session*
       (session-clear *session*))
     (values t "Session cleared"))
   :description "Clear the current session")

  (register-command
   "/model"
   (lambda (args)
     (if (null args)
         (values t (format nil "Current model: ~A" *model*))
         (progn
           (setf *model* (first args))
           (values t (format nil "Model set to: ~A" *model*)))))
   :description "Set or show the current model")

  (register-command
   "/config"
   (lambda (args)
     (cond
       ((null args)
        (values t (format nil "API Key: ~A~%Model: ~A"
                          (if *api-key* "***set***" "***not set***")
                          *model*)))
       ((string= (first args) "save")
        (save-config)
        (values t "Configuration saved"))
       ((string= (first args) "load")
        (load-config)
        (values t "Configuration loaded"))
       (t
        (values nil "Usage: /config [save|load]"))))
   :description "Show or manage configuration"))
