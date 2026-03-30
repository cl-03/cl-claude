;;;; tests/unit/test-utils.lisp - Unit tests for utilities

(in-package #:cl-claude)

(fiveam:defpackage :cl-claude-tests
  (:use #:cl #:cl-claude #:fiveam))

(in-package :cl-claude-tests)

;; Test configuration
(def-suite* cl-claude-suite
  :description "Test suite for cl-claude")

;; Config tests
(test config-basic
  (set-config "test-key" "test-value")
  (is string= (get-config "test-key") "test-value")
  (is equal (get-config "nonexistent" "default") "default"))

(test config-set-get
  (set-config "number" 42)
  (set-config "flag" t)
  (is = (get-config "number") 42)
  (is true (get-config "flag")))

;; JSON util tests
(test json-object
  (let ((obj (make-json-object "a" 1 "b" "two")))
    (is hash-table-p obj)
    (is equal (gethash "a" obj) 1)
    (is equal (gethash "b" obj) "two")))

(test json-get-value
  (let ((obj (make-hash-table :test 'equal)))
    (setf (gethash "key" obj) "value")
    (is string= (get-json-value "key" obj) "value")
    (is equal (get-json-value "missing" obj "default") "default")))

;; Command tests
(test command-parse
  (multiple-value-bind (cmd args) (parse-command "/help")
    (is string= cmd "/help")
    (is null args))
  (multiple-value-bind (cmd args) (parse-command "/model claude-sonnet")
    (is string= cmd "/model")
    (is equal args '("claude-sonnet"))))

(test command-not-slash
  (multiple-value-bind (cmd args) (parse-command "hello")
    (is null cmd)
    (is null args)))

;; Session tests
(test session-create
  (let ((session (make-session)))
    (is string-prefix-p "session-" (session-id session))
    (is null (session-messages session))
    (is string= (session-model session) *model*)))

(test session-add-message
  (let ((session (make-session)))
    (session-add-message session "user" "Hello")
    (is = (length (session-messages session)) 1)))

(test session-clear
  (let ((session (make-session)))
    (session-add-message session "user" "Test")
    (session-clear session)
    (is null (session-messages session))))

;; Tool registry tests
(test tool-register
  (let ((calls 0))
    (register-tool "test-tool"
                   (lambda (input) (incf calls))
                   :description "Test tool")
    (let ((tool (find-tool "test-tool")))
      (is tool tool)
      (is string= (tool-def-name tool) "test-tool"))
    (is = (execute-tool "test-tool" nil) 1)))

(test tool-execute-error
  (let ((result (execute-tool "nonexistent" nil)))
    (is-true (search "Unknown tool" result))))

;; String utility tests
(test substring-replace
  (is string= (replace-first-substring "hello world" "world" "lisp")
              "hello lisp")
  (is string= (replace-first-substring "hello" "x" "y")
              "hello"))

(test substring-count
  (is = (count-substring "aaa" "a") 3)
  (is = (count-substring "hello hello" "hello") 2)
  (is = (count-substring "abc" "x") 0))

(test replace-all
  (is string= (replace-all-substrings "a.b.c" "." "-")
              "a-b-c")
  (is string= (replace-all-substrings "aaa" "a" "b")
              "bbb"))

;; Glob pattern tests
(test glob-match-simple
  (is-true (match-glob-simple "*.lisp" "test.lisp"))
  (is-true (match-glob-simple "test.*" "test.lisp"))
  (is-true (match-glob-simple "*.asd" "package.asd"))
  (is-false (match-glob-simple "*.lisp" "test.py")))

;; Run all tests
(defun run-all-tests ()
  "Run all tests in the suite"
  (fiveam:run! 'cl-claude-suite))
