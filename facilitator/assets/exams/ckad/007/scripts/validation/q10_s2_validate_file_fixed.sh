#!/bin/bash

# Validate the candidate FIXED THE FILE ITSELF: a server-side dry-run of
# /opt/course/10/orders-db.yaml must pass schema validation
F=/opt/course/10/orders-db.yaml
if [ ! -f "$F" ]; then
    echo "Error: $F is missing"
    exit 1
fi

OUT=$(kubectl apply --dry-run=server -f "$F" 2>&1)
RC=$?

if echo "$OUT" | grep -qi 'connection to the server'; then
    echo "Error: cluster unreachable during dry-run check"
    exit 1
fi

if [ "$RC" -ne 0 ]; then
    echo "Error: the file still fails server-side validation (rc=$RC): $OUT"
    exit 1
fi

if ! echo "$OUT" | grep -qi 'orders-db'; then
    echo "Error: dry-run output does not mention orders-db (output: $OUT)"
    exit 1
fi

echo "Success: $F passes 'kubectl apply --dry-run=server' ($OUT)"
exit 0
