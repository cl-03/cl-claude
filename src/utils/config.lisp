;;;; src/utils/config.lisp - Configuration management

(in-package #:cl-claude)

;; Global configuration variables
(defvar *config* nil
  "Current configuration hash table")

(defvar *api-key* nil
  "Anthropic API key")

(defvar *model* "claude-sonnet-4-6-20250929"
  "Default model to use")

(defvar *config-path* nil
  "Path to configuration file")

(defun get-config-path ()
  "Get the configuration file path"
  (or *config-path*
      (let ((home (uiop/os:getenv "HOME")))
        (if home
            (merge-pathnames
             (make-pathname
              :directory '(:relative ".claude")
              :name "cl-claude-config"
              :type "json")
             (pathname home))
            (merge-pathnames
             (make-pathname
              :directory '(:relative ".claude")
              :name "cl-claude-config"
              :type "json")
             (user-homedir-pathname))))))

(defun load-config (&optional (path (get-config-path)))
  "Load configuration from file"
  (let ((config (make-hash-table :test 'equal)))
    (when (probe-file path)
      (let* ((json-str (alexandria:read-file-into-string path))
             (json-obj (jonathan:parse-json json-str :keyword? nil)))
        (when (hash-table-p json-obj)
          (setf *api-key* (gethash "api_key" json-obj))
          (setf *model* (or (gethash "model" json-obj) *model*))
          (maphash (lambda (k v)
                     (setf (gethash k config) v))
                   json-obj))))
    (setf *config* config
          *config-path* path)
    config))

(defun save-config (&optional (path (get-config-path)))
  "Save configuration to file"
  (let ((json-obj (make-hash-table :test 'equal)))
    (when *api-key*
      (setf (gethash "api_key" json-obj) *api-key*))
    (when *model*
      (setf (gethash "model" json-obj) *model*))
    (when *config*
      (maphash (lambda (k v)
                 (setf (gethash k json-obj) v))
               *config*))
    (ensure-directory (directory-namestring path))
    (with-open-file (out path
                         :direction :output
                         :if-exists :supersede
                         :if-does-not-exist :create)
      (write-string (jonathan:to-json json-obj) out))
    json-obj))

(defun get-config (key &optional (default nil))
  "Get a configuration value"
  (if *config*
      (gethash key *config* default)
      default))

(defun set-config (key value)
  "Set a configuration value"
  (unless *config*
    (setf *config* (make-hash-table :test 'equal)))
  (setf (gethash key *config*) value))
