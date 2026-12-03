#!/bin/bash

# Validate the secret literal value.

if ! kubectl get secret api-creds -n q10 > /dev/null 2>&1; then
    echo "Error: Secret api-creds does not exist in namespace q10"
    exit 1
fi

B64=$(kubectl get secret api-creds -n q10 -o jsonpath='{.data.API_KEY}' 2> /dev/null)
VAL=$(printf '%s' "$B64" | base64 -d 2> /dev/null)
if [ "$VAL" != "LmLHbYhsgWZwNifiqaRorH8T" ]; then
    echo "Error: Secret api-creds key API_KEY is '$VAL', expected the exact literal from the task"
    exit 1
fi

echo "Success: api-creds carries the exact API_KEY literal"
exit 0
