#!/bin/bash

# Validate the file content
OUT="/opt/course/13/dns.txt"
if [ -f "$OUT" ] && grep -qi "kubernetes" "$OUT"; then
    echo "Success: file contains a kubernetes DNS answer"
    exit 0
else
    echo "Error: file does not contain the DNS answer"
    exit 1
fi
