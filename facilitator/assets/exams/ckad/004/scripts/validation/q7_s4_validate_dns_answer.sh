#!/bin/bash

# Validate an actual DNS answer was captured

OUT="/opt/course/7/dns.txt"
if [ -f "$OUT" ] && grep -q 'Address' "$OUT"; then
    echo "Success: file contains a DNS answer"
    exit 0
else
    echo "Error: file contains no DNS answer"
    exit 1
fi
