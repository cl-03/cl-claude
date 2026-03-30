;;;; src/core/session.lisp - Session management

(in-package #:cl-claude)

(defstruct session
  "Represents a conversation session"
  (id (generate-session-id) :type string)
  (messages '() :type list)
  (created-at (get-universal-time) :type integer)
  (updated-at (get-universal-time) :type integer)
  (model nil :type (or null string))
  (system-prompt nil :type (or null string)))

(defvar *session* nil
  "Current active session")

(defvar *session-counter* 0
  "Counter for generating session IDs")

(defun generate-session-id ()
  "Generate a unique session ID"
  (format nil "session-~A-~A"
          (incf *session-counter*)
          (get-universal-time)))

(defun make-session (&key model system-prompt)
  "Create a new session"
  (make-session
   :model (or model *model*)
   :system-prompt system-prompt))

(defun session-add-message (session role content &optional tool-calls tool-results)
  "Add a message to the session"
  (let ((msg (make-hash-table :test 'equal)))
    (setf (gethash "role" msg) role)
    (setf (gethash "content" msg) content)
    (when tool-calls
      (setf (gethash "tool_calls" msg) tool-calls))
    (when tool-results
      (setf (gethash "tool_results" msg) tool-results))
    (push msg (session-messages session))
    (setf (session-updated-at session) (get-universal-time))
    msg))

(defun session-clear (session)
  "Clear all messages from a session"
  (setf (session-messages session) '())
  (setf (session-updated-at session) (get-universal-time))
  session)

(defun session-get-messages (session)
  "Get messages in chronological order (oldest first)"
  (nreverse (session-messages session)))

(defun session-to-api-format (session)
  "Convert session messages to API format"
  (let ((messages '()))
    ;; Add system prompt if present
    (when (session-system-prompt session)
      (push (make-json-object
             "role" "system"
             "content" (session-system-prompt session))
            messages))
    ;; Add all messages
    (dolist (msg (session-get-messages session))
      (push msg messages))
    (nreverse messages)))

(defun session-set-system-prompt (session prompt)
  "Set the system prompt for a session"
  (setf (session-system-prompt session) prompt)
  session)
