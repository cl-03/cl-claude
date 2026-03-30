;;; install-quicklisp.lisp - Install Quicklisp and cl-claude dependencies

;; Load the Quicklisp installer
(load "D:/quicklisp.lisp")

;; Install Quicklisp
(quicklisp-quickstart:install)

;; Load Quicklisp
(load #P"D:/quicklisp/setup.lisp")

;; Add Quicklisp to SBCL init file
(ql:add-to-init-file)

;; Install required dependencies
(format t "~%Installing dependencies...~%")
(ql:quickload '(:dexador :jonathan :cl-fad :bordeaux-threads :lparallel :log4cl :fiveam :uiop) :prompt nil)

(format t "~%Quicklisp and dependencies installed successfully!~%")

;; Save core image and exit
(sb-ext:quit)
