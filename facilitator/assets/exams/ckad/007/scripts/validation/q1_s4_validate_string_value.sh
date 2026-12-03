#!/bin/bash

# Validate ConfigMap blog-webchart-msg carries message exactly "007" (--set-string, not --set)

if ! kubectl get configmap blog-webchart-msg -n q01 > /dev/null 2>&1; then
    echo "Error: configmap blog-webchart-msg not found in q01 - was release blog installed?"
    exit 1
fi

MESSAGE=$(kubectl get configmap blog-webchart-msg -n q01 -o jsonpath='{.data.message}' 2>/dev/null)

if [ "$MESSAGE" = "007" ]; then
    echo "Success: configmap blog-webchart-msg carries the exact string 007"
    exit 0
fi
echo "Error: configmap message is '$MESSAGE', expected the exact string 007 (a plain --set message=007 stores the number 7 - use --set-string)"
exit 1
