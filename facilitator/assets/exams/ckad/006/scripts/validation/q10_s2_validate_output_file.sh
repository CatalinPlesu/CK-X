#!/bin/bash

# Validate the debug output file exists and is not empty

OUT="/opt/course/10/debug-output.txt"
if [ -f "$OUT" ] && [ -s "$OUT" ]; then
    echo "Success: /opt/course/10/debug-output.txt exists and is not empty"
    exit 0
else
    echo "Error: /opt/course/10/debug-output.txt is missing or empty"
    exit 1
fi
