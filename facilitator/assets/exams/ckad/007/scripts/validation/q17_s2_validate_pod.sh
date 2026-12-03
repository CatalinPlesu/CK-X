#!/bin/bash

# GATE (0 pts): pod tokens exists, is Running, and uses ServiceAccount reader.
# Checks 3 and 4 depend on this pod; their Error messages report this root cause.

if ! kubectl get pod tokens -n q17 > /dev/null 2>&1; then
    echo "Error: pod 'tokens' does not exist in namespace q17 - the mounted-token checks cannot pass without it"
    exit 1
fi

SA=$(kubectl get pod tokens -n q17 -o jsonpath='{.spec.serviceAccountName}' 2>/dev/null)
if [ "$SA" != "reader" ]; then
    echo "Error: pod tokens uses serviceAccountName '$SA' (expected reader) - the token checks depend on this"
    exit 1
fi

PHASE=""
for i in $(seq 1 10); do
    PHASE=$(kubectl get pod tokens -n q17 -o jsonpath='{.status.phase}' 2>/dev/null)
    [ "$PHASE" = "Running" ] && break
    sleep 3
done

if [ "$PHASE" = "Running" ]; then
    echo "Success: pod tokens is Running with ServiceAccount reader"
    exit 0
else
    echo "Error: pod tokens is in phase '$PHASE' (expected Running) - the token checks depend on this pod"
    exit 1
fi
