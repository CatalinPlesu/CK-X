#!/bin/bash

# Validate engines.txt equals the LIVE enum from the CRD, one per line, sorted
F=/opt/course/10/out/engines.txt
CRD=databases.q10.exam.example.com

if [ ! -f "$F" ]; then
    echo "Error: $F is missing"
    exit 1
fi

if ! kubectl get crd "$CRD" &> /dev/null; then
    echo "Error: CRD 'databases.q10.exam.example.com' not found"
    exit 1
fi

LIVE=$(kubectl get crd "$CRD" -o jsonpath='{.spec.versions[0].schema.openAPIV3Schema.properties.spec.properties.engine.enum[*]}' 2>/dev/null)
if [ -z "$LIVE" ]; then
    echo "Error: could not read the engine enum from the live CRD"
    exit 1
fi

EXPECTED=$(printf '%s\n' $LIVE | grep -v '^[[:space:]]*$' | sort)
ACTUAL=$(grep -v '^[[:space:]]*$' "$F" | sed 's/[[:space:]]*$//' | sort)

if [ "$EXPECTED" = "$ACTUAL" ]; then
    echo "Success: $F equals the live engine enum sorted one per line ($(echo "$ACTUAL" | tr '\n' ' '))"
    exit 0
else
    echo "Error: $F content mismatch - want ($(echo "$EXPECTED" | tr '\n' ' ')) got ($(echo "$ACTUAL" | tr '\n' ' '))"
    exit 1
fi
