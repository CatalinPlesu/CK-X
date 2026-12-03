#!/bin/bash

# Validate the SRV lookup output file exists and is not empty

OUT="/opt/course/9/srv.txt"
if [ -f "$OUT" ] && [ -s "$OUT" ]; then
    echo "Success: /opt/course/9/srv.txt exists and is not empty"
    exit 0
else
    echo "Error: /opt/course/9/srv.txt is missing or empty"
    exit 1
fi
