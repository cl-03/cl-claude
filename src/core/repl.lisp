;;;; src/core/repl.lisp - Main REPL loop

(in-package #:cl-claude)

(defvar *running* nil
  "Whether the REPL is running")

(defvar *prompt* "➜ "
  "REPL prompt string")

(defvar *multiline-prompt* "» "
  "Multiline continuation prompt")

(defvar *history* '()
  "Command history")

(defvar *max-history* 1000
  "Maximum history size")

(defun add-to-history (item)
  "Add an item to history"
  (push item *history*)
  (when (> (length *history*) *max-history*)
    (setf *history* (subseq *history* 0 *max-history*))))

(defun read-input (&optional (prompt *prompt*))
  "Read a line of input from the user"
  (princ prompt)
  (finish-output)
  (let ((input (read-line)))
    (when (and input (plusp (length input)))
      (add-to-history input))
    input))

(defun print-welcome ()
  "Print welcome message"
  (format t "~%")
  (format t "===============================================~%")
  (format t "  CL-CLAUDE - Pure Common Lisp Claude Code~%")
  (format t "===============================================~%")
  (format t "~%")
  (format t "Type /help for available commands.~%")
  (format t "Type /exit to quit.~%")
  (format t "~%"))

(defun print-response (response)
  "Print a response with formatting"
  (when response
    (format t "~%~A~%" response)))

(defun handle-tool-calls (tool-calls)
  "Handle tool calls from API response"
  (when tool-calls
    (loop for tool-call across tool-call
          collect
          (let* ((tool-name (get-json-value "name" tool-call))
                 (tool-input (get-json-value "input" tool-call))
                 (tool-id (get-json-value "id" tool-call)))
            (format t "~%[Tool: ~A]~%" tool-name)
            (let ((result (execute-tool tool-name tool-input)))
              (format t "[Result: ~A]~%"
                      (if (stringp result)
                          (subseq result 0 (min 100 (length result)))
                          "completed"))
              (list :id tool-id
                    :name tool-name
                    :result result))))))

(defun process-user-input (input)
  "Process user input and return response"
  (cond
    ;; Empty input
    ((or (null input) (zerop (length input)))
     (values t nil))

    ;; Command
    ((char= (char input 0) #\/)
     (multiple-value-bind (cmd-name args) (parse-command input)
       (if cmd-name
           (multiple-value-bind (success result)
               (execute-command cmd-name args)
             (if (eq cmd-name "/exit")
                 (setf *running* nil))
             (print-response result)
             (values success result))
           ;; Not a valid command, treat as normal input
           (process-as-chat input))))

    ;; Normal chat input
    (t
     (process-as-chat input))))

(defun process-as-chat (input)
  "Process input as a chat message"
  (unless *session*
    (setf *session* (make-session)))

  ;; Add user message to session
  (session-add-message *session* "user" input)

  ;; Call API
  (let* ((messages (session-to-api-format *session*))
         (response (call-anthropic-api messages *model*)))
    (when response
      (let ((content (get-json-value "content" response))
            (tool-calls (get-json-value "tool_calls" response)))
        ;; Add assistant response to session
        (session-add-message *session* "assistant" content)

        ;; Handle tool calls if any
        (when tool-calls
          (let ((results (handle-tool-calls tool-calls)))
            ;; Send tool results back to API
            ;; ... (handled in API integration)
            ))

        (print-response content)
        (values t content)))))

(defun run-repl (&key interactive)
  "Run the main REPL loop"
  (declare (ignore interactive))

  ;; Initialize
  (load-config)
  (init-built-in-commands)
  (print-welcome)

  (setf *running* t
        *session* (make-session))

  ;; Main loop
  (loop while *running*
        do (handler-case
               (let ((input (read-input *prompt*)))
                 (process-user-input input))
             (error (e)
               (format t "~%[Error: ~A]~%" (princ-to-string e))
               (finish-output))
             (end-of-file ()
               (setf *running* nil)))
        finally (format t "~%Goodbye!~%"))

  nil)

(defun main ()
  "Main entry point"
  (run-repl))
