#!/bin/bash

# Validate phases.txt equals the live '<name> <status.phase>' lines (the
# controller sets status.phase itself, so reading it is legitimate here)
F=/opt/course/11/out/phases.txt
if [ ! -f "$F" ]; then
    echo "Error: $F is missing"
    exit 1
fi

LIVE=$(kubectl get certs -n q11 -o jsonpath='{range .items[*]}{.metadata.name}{" "}{.status.phase}{"\n"}{end}' 2>/dev/null | grep -v '^[[:space:]]*$')
if [ -z "$LIVE" ]; then
    echo "Error: no Certs with a status.phase found in q11 - operator has not reconciled"
    exit 1
fi

EXPECTED=$(echo "$LIVE" | sed 's/[[:space:]]*$//' | sort)
ACTUAL=$(grep -v '^[[:space:]]*$' "$F" | sed 's/[[:space:]]*$//' | sort)

if [ "$EXPECTED" = "$ACTUAL" ]; then
    echo "Success: $F equals live cert phases sorted ($(echo "$EXPECTED" | tr '\n' '|'))"
    exit 0
else
    echo "Error: $F content mismatch - want ($(echo "$EXPECTED" | tr '\n' ' ')) got ($(echo "$ACTUAL" | tr '\n' ' '))"
    exit 1
fi
