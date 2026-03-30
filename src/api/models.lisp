;;;; src/api/models.lisp - API data models

(in-package #:cl-claude)

;; Message types
(defstruct message
  "Represents a conversation message"
  (role "" :type string)
  (content "" :type (or string null))
  (tool-calls nil :type (or null list))
  (tool-results nil :type (or null list)))

;; Tool definition
(defstruct tool
  "Represents an available tool"
  (name "" :type string)
  (description "" :type string)
  (input-schema nil :type (or null hash-table)))

;; API request
(defstruct api-request
  "Represents an API request"
  (model "" :type string)
  (max-tokens 4096 :type integer)
  (messages '() :type list)
  (tools '() :type list)
  (stream nil :type boolean)
  (system nil :type (or null string)))

;; API response
(defstruct api-response
  "Represents an API response"
  (id "" :type string)
  (model "" :type string)
  (content nil :type (or null list))
  (role "" :type string)
  (stop-reason nil :type (or null string))
  (usage nil :type (or null hash-table)))

;; Content blocks
(defstruct text-block
  "Text content block"
  (type "text" :type string)
  (text "" :type string))

(defstruct tool-use-block
  "Tool use content block"
  (type "tool_use" :type string)
  (id "" :type string)
  (name "" :type string)
  (input nil :type (or null hash-table)))

(defun message-to-json (message)
  "Convert a message to JSON format"
  (let ((obj (make-hash-table :test 'equal)))
    (setf (gethash "role" obj) (message-role message))
    (if (message-content message)
        (setf (gethash "content" obj) (message-content message))
        (setf (gethash "content" obj) '()))
    (when (message-tool-calls message)
      (setf (gethash "tool_calls" obj) (message-tool-calls message)))
    obj))

(defun tool-to-json (tool)
  "Convert a tool definition to JSON format"
  (let ((obj (make-hash-table :test 'equal)))
    (setf (gethash "name" obj) (tool-name tool))
    (setf (gethash "description" obj) (tool-description tool))
    (setf (gethash "input_schema" obj) (tool-input-schema tool))
    obj))

(defun make-text-block (text)
  "Create a text content block"
  (make-text-block :text text))

(defun make-tool-use-block (id name input)
  "Create a tool use content block"
  (make-tool-use-block :id id :name name :input input))

(defun parse-response (json)
  "Parse an API response from JSON"
  (when json
    (make-api-response
     :id (get-json-value "id" json "")
     :model (get-json-value "model" json "")
     :content (get-json-value "content" json nil)
     :role (get-json-value "role" json "")
     :stop-reason (get-json-value "stop_reason" json nil)
     :usage (get-json-value "usage" json nil))))
