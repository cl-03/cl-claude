;;;; src/tools/tool-registry.lisp - Tool registry and execution

(in-package #:cl-claude)

(defvar *tool-registry* (make-hash-table :test 'equal)
  "Registry of available tools")

(defstruct tool-def
  "Tool definition"
  (name "" :type string)
  (description "" :type string)
  (handler nil :type function)
  (schema nil :type (or null hash-table)))

(defun register-tool (name handler &key description schema)
  "Register a new tool"
  (let ((tool (make-tool-def
               :name name
               :description (or description "")
               :handler handler
               :schema schema)))
    (setf (gethash name *tool-registry*) tool)
    tool))

(defun find-tool (name)
  "Find a tool by name"
  (gethash name *tool-registry*))

(defun execute-tool (name input)
  "Execute a tool with the given input"
  (let ((tool (find-tool name)))
    (if tool
        (handler-case
            (funcall (tool-def-handler tool) input)
          (error (e)
            (format nil "Tool execution error: ~A" (princ-to-string e))))
        (format nil "Unknown tool: ~A" name))))

(defun list-tools ()
  "List all registered tools"
  (let ((result '()))
    (maphash (lambda (k v)
               (push (list (tool-def-name v)
                           (tool-def-description v))
                     result))
             *tool-registry*)
    (nreverse result)))

(defun init-built-in-tools ()
  "Initialize all built-in tools"
  ;; Tools are initialized in their respective files
  ;; This function ensures they are loaded
  (init-bash-tool)
  (init-read-tool)
  (init-write-tool)
  (init-edit-tool)
  (init-glob-tool)
  (init-grep-tool))

(defun get-tool-schema (name)
  "Get the JSON schema for a tool"
  (let ((tool (find-tool name)))
    (when tool
      (tool-def-schema tool))))
