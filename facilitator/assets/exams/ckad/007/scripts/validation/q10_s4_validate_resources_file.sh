#!/bin/bash

# Validate resources.txt equals the live
# 'kubectl api-resources --api-group=q10.exam.example.com -o name' output
F=/opt/course/10/out/resources.txt

if [ ! -f "$F" ]; then
    echo "Error: $F is missing"
    exit 1
fi

LIVE=$(kubectl api-resources --api-group=q10.exam.example.com -o name 2>/dev/null)
if [ -z "$LIVE" ]; then
    echo "Error: live api-resources query returned nothing - CRD databases.q10.exam.example.com not serving"
    exit 1
fi

EXPECTED=$(echo "$LIVE" | grep -v '^[[:space:]]*$' | sort)
ACTUAL=$(grep -v '^[[:space:]]*$' "$F" | sed 's/[[:space:]]*$//' | sort)

if [ "$EXPECTED" = "$ACTUAL" ]; then
    echo "Success: $F equals live api-resources output ($(echo "$ACTUAL" | tr '\n' ' '))"
    exit 0
else
    echo "Error: $F content mismatch - want ($(echo "$EXPECTED" | tr '\n' ' ')) got ($(echo "$ACTUAL" | tr '\n' ' '))"
    exit 1
fi
