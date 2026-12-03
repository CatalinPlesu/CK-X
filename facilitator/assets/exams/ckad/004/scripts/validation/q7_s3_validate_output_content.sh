#!/bin/bash

# Validate the lookup content

OUT="/opt/course/7/dns.txt"
if [ -f "$OUT" ] && grep -q 'kubernetes.default.svc' "$OUT"; then
    echo "Success: file contains the kubernetes.default.svc lookup"
    exit 0
else
    echo "Error: file does not contain the kubernetes.default.svc lookup"
    exit 1
fi
