#!/bin/bash
# Quick start script for cl-claude

# Check if SBCL is available
if ! command -v sbcl &> /dev/null; then
    echo "Error: SBCL is not installed or not in PATH"
    echo "Please install SBCL first:"
    echo "  - Ubuntu/Debian: sudo apt install sbcl"
    echo "  - macOS: brew install sbcl"
    echo "  - Windows: Download from http://www.sbcl.org/platform.html"
    exit 1
fi

# Change to script directory
cd "$(dirname "$0")"

# Run cl-claude
echo "Starting cl-claude..."
sbcl --load main.lisp --eval "(cl-claude::main)"
