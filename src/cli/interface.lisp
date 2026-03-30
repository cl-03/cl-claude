;;;; src/cli/interface.lisp - CLI interface

(in-package #:cl-claude)

(defvar *color-enabled* t
  "Whether to use colored output")

(defvar *verbose* nil
  "Whether to show verbose output")

;; ANSI color codes
(defparameter +color-reset+ "~C[0m")
(defparameter +color-bold+ "~C[1m")
(defparameter +color-red+ "~C[31m")
(defparameter +color-green+ "~C[32m")
(defparameter +color-yellow+ "~C[33m")
(defparameter +color-blue+ "~C[34m")
(defparameter +color-magenta+ "~C[35m")
(defparameter +color-cyan+ "~C[36m")

(defun color-string (color str)
  "Wrap a string with color codes"
  (if *color-enabled*
      (format nil "~A~A~A"
              #\Esc color str #\Esc "[0m")
      str))

(defun print-error (msg)
  "Print an error message in red"
  (format t (concatenate 'string +color-red+ "~A" +color-reset+)
          #\Esc msg #\Esc)
  (finish-output))

(defun print-success (msg)
  "Print a success message in green"
  (format t (concatenate 'string +color-green+ "~A" +color-reset+)
          #\Esc msg #\Esc)
  (finish-output))

(defun print-warning (msg)
  "Print a warning message in yellow"
  (format t (concatenate 'string +color-yellow+ "~A" +color-reset+)
          #\Esc msg #\Esc)
  (finish-output))

(defun print-info (msg)
  "Print an info message in blue"
  (format t (concatenate 'string +color-blue+ "~A" +color-reset+)
          #\Esc msg #\Esc)
  (finish-output))

(defun print-tool-call (tool-name params)
  "Print a tool call being made"
  (format t (concatenate 'string +color-cyan+ "[Calling ~A...]~%")
          #\Esc tool-name #\Esc)
  (when *verbose*
    (format t "  Parameters: ~A~%" params))
  (finish-output))

(defun print-tool-result (tool-name result)
  "Print a tool call result"
  (format t (concatenate 'string +color-green+ "[~A completed]~%")
          #\Esc tool-name #\Esc)
  (when *verbose*
    (let ((result-str (if (stringp result)
                          result
                          (princ-to-string result))))
      (format t "  Result: ~A~%"
              (if (> (length result-str) 200)
                  (concatenate 'string (subseq result-str 0 200) "...")
                  result-str))))
  (finish-output))

(defun format-file-path (path)
  "Format a file path for display"
  (color-string +color-cyan+ path))

(defun format-code-block (code language)
  "Format a code block for display"
  (format t "~%```~A~%" (or language ""))
  (format t "~A~%" code)
  (format t "```~%"))

(defun parse-cli-args (args)
  "Parse command line arguments"
  (let ((result '())
        (i 0))
    (loop while (< i (length args))
          do (let ((arg (aref args i)))
               (cond
                 ((string= arg "--help")
                  (push '(:help . t) result))
                 ((string= arg "--version")
                  (push '(:version . t) result))
                 ((string= arg "--verbose")
                  (push '(:verbose . t) result)
                  (setf *verbose* t))
                 ((string= arg "--no-color")
                  (setf *color-enabled* nil))
                 ((string= arg "--model")
                  (incf i)
                  (when (< i (length args))
                    (push (cons :model (aref args i)) result)
                    (setf *model* (aref args i))))
                 ((string= arg "--api-key")
                  (incf i)
                  (when (< i (length args))
                    (push (cons :api-key (aref args i)) result)
                    (setf *api-key* (aref args i))))
                 (t
                  (push (cons :arg arg) result))))
             (incf i))
    (nreverse result)))

(defun print-usage ()
  "Print usage information"
  (format t "Usage: cl-claude [OPTIONS]~%")
  (format t "~%Options:~%")
  (format t "  --model MODEL     Set the model to use~%")
  (format t "  --api-key KEY     Set the API key~%")
  (format t "  --verbose         Enable verbose output~%")
  (format t "  --no-color        Disable colored output~%")
  (format t "  --help            Show this help message~%")
  (format t "  --version         Show version information~%")
  (format t "~%Commands:~%")
  (format t "  /help             Show available commands~%")
  (format t "  /exit             Exit the application~%")
  (format t "  /clear            Clear the current session~%")
  (format t "  /model            Set or show the current model~%")
  (format t "  /config           Manage configuration~%"))

(defun print-version ()
  "Print version information"
  (format t "cl-claude version 0.1.0~%"))
