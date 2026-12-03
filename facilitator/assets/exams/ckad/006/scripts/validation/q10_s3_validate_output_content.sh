#!/bin/bash

# Validate the output shows a SUCCESSFUL connectivity result.
# A successful ping shows '64 bytes ...' reply lines; a successful nslookup
# shows a Name: line plus an Address answer. NXDOMAIN output has neither -
# it only carries the DNS server's own Address line.

OUT="/opt/course/10/debug-output.txt"

if [ -f "$OUT" ] && grep -q '64 bytes' "$OUT"; then
    echo "Success: output shows successful ping replies from kubernetes.default"
    exit 0
fi

if [ -f "$OUT" ] && grep -q 'kubernetes.default' "$OUT" \
   && grep -qiE '^Name:' "$OUT" \
   && grep -qE 'Address[[:space:]]*[0-9]*:' "$OUT"; then
    echo "Success: output shows a successful DNS resolution of kubernetes.default"
    exit 0
fi

echo "Error: /opt/course/10/debug-output.txt shows no successful connectivity result"
exit 1
