;;; cl-claude.el --- Emacs/SLIME configuration for cl-claude  -*- lexical-binding: t; -*-

;; Add this to your .emacs or init.el to quickly load cl-claude

(defvar cl-claude-dir "D:/Claude/cl-claude/"
  "Directory where cl-claude is located.")

(defun cl-claude-load ()
  "Load cl-claude project in SLIME."
  (interactive)
  (slime-restart-inferior-lisp)
  (sleep-for 1)
  (slime-eval
   `(progn
      (load ,(expand-file-name "C:/Users/Administrator/quicklisp/setup.lisp"))
      (pushnew ,(expand-file-name cl-claude-dir) asdf:*central-registry* :test 'equal)
      (ql:quickload '(:dexador :jonathan :cl-fad :bordeaux-threads :lparallel :log4cl :fiveam :uiop :alexandria) :prompt nil)
      (asdf:load-system :cl-claude)
      (format t "~%~%===============================================~%")
      (format t "  CL-CLAUDE loaded successfully!~%")
      (format t "===============================================~%")
      (format t "~%Type (cl-claude:run-repl) to start.~%"))))

(defun cl-claude-run ()
  "Run cl-claude REPL."
  (interactive)
  (slime-eval '(cl-claude:run-repl)))

;; Convenience key bindings (optional)
;; C-c c l - Load cl-claude
;; C-c c r - Run cl-claude REPL
(global-set-key (kbd "C-c c l") 'cl-claude-load)
(global-set-key (kbd "C-c c r") 'cl-claude-run)

(provide 'cl-claude)
