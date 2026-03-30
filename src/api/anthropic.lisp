;;;; src/api/anthropic.lisp - Anthropic API client

(in-package #:cl-claude)

(defvar *api-base-url* "https://api.anthropic.com"
  "Anthropic API base URL")

(defvar *api-version* "2023-06-01"
  "API version header")

(defvar *request-timeout* 120000
  "Request timeout in milliseconds (2 minutes)")

(defun make-auth-headers ()
  "Create authentication headers"
  (let ((headers (make-hash-table :test 'equal)))
    (setf (gethash "x-api-key" headers) *api-key*)
    (setf (gethash "anthropic-version" headers) *api-version*)
    (setf (gethash "content-type" headers) "application/json")
    headers))

(defun build-messages-request (messages model &optional tools system-prompt)
  "Build a Messages API request body"
  (let ((body (make-hash-table :test 'equal)))
    (setf (gethash "model" body) model)
    (setf (gethash "max_tokens" body) 4096)
    (setf (gethash "messages" body) messages)
    (when tools
      (setf (gethash "tools" body) tools))
    (when system-prompt
      (setf (gethash "system" body) system-prompt))
    body))

(defun call-anthropic-api (messages model &optional tools)
  "Call the Anthropic Messages API"
  (unless *api-key*
    (warn "API key not set. Set *api-key* or use /config to configure.")
    (return-from call-anthropic-api
      (make-hash-table :test 'equal
                       "content" "API key not configured. Use /config to set your API key.")))

  (let* ((request-body (build-messages-request messages model tools))
         (headers (make-auth-headers))
         (url (concatenate 'string *api-base-url* "/v1/messages"))
         (json-body (jonathan:to-json request-body)))
    (handler-case
        (let ((response (dex:post url
                                  :headers (hash-table-to-alist headers)
                                  :content json-body
                                  :timeout *request-timeout*)))
          (when (and (stringp response)
                     (plusp (length response)))
            (jonathan:parse-json response :keyword? nil)))
      (error (e)
        (format t "~%[API Error: ~A]~%" (princ-to-string e))
        (make-hash-table :test 'equal
                         "content" (format nil "API request failed: ~A" (princ-to-string e)))))))

(defun hash-table-to-alist (ht)
  "Convert a hash table to an association list"
  (let ((alist '()))
    (maphash (lambda (k v)
               (push (cons (string k) v) alist))
             ht)
    alist))

(defun call-anthropic-streaming (messages model callback &optional tools)
  "Call the Anthropic API with streaming support"
  (declare (ignorable messages model callback tools))
  ;; Streaming implementation would go here
  ;; Requires more complex HTTP handling for SSE
  (warn "Streaming not yet implemented"))

(defun extract-content-from-response (response)
  "Extract text content from an API response"
  (when response
    (let ((content (gethash "content" response)))
      (when (and (vectorp content)
                 (> (length content) 0))
        (let ((first-block (aref content 0)))
          (if (hash-table-p first-block)
              (gethash "text" first-block "")
              (if (stringp first-block)
                  first-block
                  "")))))))

(defun extract-tool-calls-from-response (response)
  "Extract tool calls from an API response"
  (when response
    (let ((content (gethash "content" response)))
      (when (vectorp content)
        (let ((tool-calls '()))
          (loop for i from 0 below (length content)
                for block = (aref content i)
                when (and (hash-table-p block)
                          (string= (gethash "type" block) "tool_use"))
                  do (push block tool-calls))
          (nreverse tool-calls))))))

;; Tool definitions for API
(defun build-tool-definitions ()
  "Build tool definitions for the API request"
  (let ((tools '()))
    ;; Bash tool
    (push (make-hash-table :test 'equal
                           "name" "Bash"
                           "description" "Execute a bash command"
                           "input_schema"
                           (make-hash-table :test 'equal
                                            "type" "object"
                                            "properties"
                                            (make-hash-table :test 'equal
                                                             "command"
                                                             (make-hash-table :test 'equal
                                                                              "type" "string"
                                                                              "description" "The bash command to execute"))
                                            "required" #("command")))
          tools)
    ;; Read tool
    (push (make-hash-table :test 'equal
                           "name" "Read"
                           "description" "Read the contents of a file"
                           "input_schema"
                           (make-hash-table :test 'equal
                                            "type" "object"
                                            "properties"
                                            (make-hash-table :test 'equal
                                                             "file_path"
                                                             (make-hash-table :test 'equal
                                                                              "type" "string"
                                                                              "description" "The path to the file to read"))
                                            "required" #("file_path")))
          tools)
    ;; Write tool
    (push (make-hash-table :test 'equal
                           "name" "Write"
                           "description" "Write contents to a file"
                           "input_schema"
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
                                            "required" #("file_path" "content"))
          tools)
    ;; Edit tool
    (push (make-hash-table :test 'equal
                           "name" "Edit"
                           "description" "Edit a file by replacing text"
                           "input_schema"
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
                                            "required" #("file_path" "old_string" "new_string")))
          tools)
    ;; Glob tool
    (push (make-hash-table :test 'equal
                           "name" "Glob"
                           "description" "Search for files matching a glob pattern"
                           "input_schema"
                           (make-hash-table :test 'equal
                                            "type" "object"
                                            "properties"
                                            (make-hash-table :test 'equal
                                                             "pattern"
                                                             (make-hash-table :test 'equal
                                                                              "type" "string"
                                                                              "description" "The glob pattern to match"))
                                            "required" #("pattern")))
          tools)
    ;; Grep tool
    (push (make-hash-table :test 'equal
                           "name" "Grep"
                           "description" "Search for a pattern in files"
                           "input_schema"
                           (make-hash-table :test 'equal
                                            "type" "object"
                                            "properties"
                                            (make-hash-table :test 'equal
                                                             "pattern"
                                                             (make-hash-table :test 'equal
                                                                              "type" "string"
                                                                              "description" "The regular expression pattern to search for"))
                                            (make-hash-table :test 'equal
                                                             "file_path"
                                                             (make-hash-table :test 'equal
                                                                              "type" "string"
                                                                              "description" "Optional file path to search in"))
                                            "required" #("pattern")))
          tools)
    (nreverse tools)))
