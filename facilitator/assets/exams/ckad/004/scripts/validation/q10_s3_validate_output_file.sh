#!/bin/bash

# Validate the output file

OUT="/opt/course/10/srv.txt"
if [ -f "$OUT" ] && [ -s "$OUT" ]; then
    echo "Success: output file $OUT exists and is not empty"
    exit 0
else
    echo "Error: output file $OUT missing or empty"
    exit 1
fi
