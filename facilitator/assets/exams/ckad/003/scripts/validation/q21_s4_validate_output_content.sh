#!/bin/bash

# Validate the file content
OUT="/opt/course/21/srv.txt"
if [ -f "$OUT" ] && grep -q "savings-headless" "$OUT" 2>/dev/null; then
    echo "Success: file references savings-headless"
    exit 0
else
    echo "Error: file does not reference savings-headless"
    exit 1
fi
