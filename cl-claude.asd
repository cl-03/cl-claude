;;;; cl-claude.asd - ASDF system definition for Pure Common Lisp Claude Code Clone

(asdf:defsystem #:cl-claude
  :version "0.1.0"
  :description "A pure Common Lisp implementation of Claude Code CLI"
  :author "Claude Code Clone"
  :license "MIT"
  :depends-on (#:dexador
               #:jonathan
               #:cl-fad
               #:bordeaux-threads
               #:lparallel
               #:log4cl
               #:fiveam
               #:uiop
               #:alexandria)
  :serial t
  :components
  ((:file "package")
   (:module "src"
    :serial t
    :components
    ((:module "utils"
      :serial t
      :components
      ((:file "config")
       (:file "json-util")))
     (:module "core"
      :serial t
      :components
      ((:file "session")
       (:file "command")
       (:file "repl")))
     (:module "cli"
      :serial t
      :components
      ((:file "interface")
       (:file "readline-util")))
     (:module "api"
      :serial t
      :components
      ((:file "models")
       (:file "anthropic")))
     (:module "tools"
      :serial t
      :components
      ((:file "tool-registry")
       (:file "bash")
       (:file "read")
       (:file "write")
       (:file "edit")
       (:file "glob")
       (:file "grep"))))))
  :pathname #P"./")

;; Test system definition
(asdf:defsystem #:cl-claude-tests
  :description "Unit tests for cl-claude"
  :license "MIT"
  :depends-on (#:cl-claude #:fiveam)
  :serial t
  :components
  ((:file "tests/unit/test-utils"))
  :perform (test-op (o c)
             (symbol-call :fiveam :run! :cl-claude-suite))
  :pathname #P"./")
