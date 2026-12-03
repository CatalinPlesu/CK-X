#!/bin/bash

# Validate the file contains the kubernetes.default.svc DNS lookup answer

OUT="/opt/course/10/dns.txt"
if [ -f "$OUT" ] && grep -q 'kubernetes.default.svc' "$OUT" && grep -qi 'address' "$OUT"; then
    echo "Success: file contains the kubernetes.default.svc lookup answer"
    exit 0
else
    echo "Error: file does not contain the kubernetes.default.svc DNS answer"
    exit 1
fi
