;;;; package.lisp - Package definition for cl-claude

(defpackage #:cl-claude
  (:nicknames #:cl-cd)
  (:use #:cl)
  ;; Exported symbols - main interface
  (:export
   ;; Main entry point
   #:run-repl
   #:main

   ;; Configuration
   #:*config*
   #:*api-key*
   #:*model*
   #:load-config
   #:save-config

   ;; Session management
   #:*session*
   #:make-session
   #:session-add-message
   #:session-clear

   ;; Command system
   #:parse-command
   #:execute-command
   #:register-command

   ;; Tool system
   #:*tools*
   #:register-tool
   #:execute-tool
   #:find-tool

   ;; API client
   #:call-anthropic-api
   #:make-message-request
   #:process-response

   ;; Utilities
   #:read-file-safe
   #:write-file-safe
   #:ensure-directory))
