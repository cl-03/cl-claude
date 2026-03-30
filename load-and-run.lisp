;;; load-cl-claude.lisp - Load cl-claude in Emacs/SLIME environment

;; Load Quicklisp
(load #P"C:/Users/Administrator/quicklisp/setup.lisp")

;; Add project directory to ASDF source registry
(pushnew #P"D:/Claude/cl-claude/" asdf:*central-registry* :test 'equal)

;; Load required dependencies
(format t "~%Loading dependencies...~%")
(ql:quickload '(:dexador :jonathan :cl-fad :bordeaux-threads :lparallel :log4cl :fiveam :uiop :alexandria) :prompt nil)

;; Load cl-claude system
(format t "~%Loading cl-claude...~%")
(asdf:load-system :cl-claude)

(format t "~%===============================================~%")
(format t "  CL-CLAUDE loaded successfully!~%")
(format t "===============================================~%")
(format t "~%Usage in SLIME:~%")
(format t "  M-x slime~%")
(format t "  (cl-claude:run-repl)~%")
(format t "~%Or load this file in Emacs:~%")
(format t "  M-x load-file ~D:/Claude/cl-claude/load-cl-claude.lisp~%")
