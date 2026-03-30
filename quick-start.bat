@echo off
REM quick-start.bat - Quick start script for cl-claude in SLIME/Emacs

echo ===============================================
echo   CL-CLAUDE - Pure Common Lisp Claude Code
echo ===============================================
echo.
echo Starting SBCL with cl-claude...
echo.
echo In SLIME, run: (cl-claude:run-repl)
echo.

D:\SBCL\sbcl.exe --load "D:\Claude\cl-claude\load-and-run.lisp"

pause
