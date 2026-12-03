#!/bin/bash

# Validate no pod is CrashLoopBackOff in qa anymore.

if ! kubectl get deployment payments -n qa > /dev/null 2>&1; then
    echo "Error: Deployment payments does not exist in namespace qa - it was never fixed"
    exit 1
fi

BAD=$(kubectl get pods -n qa --no-headers 2> /dev/null | awk '$3 ~ /CrashLoopBackOff|Error/ {c++} END{print c+0}')
if [ "${BAD}" -gt 0 ] 2> /dev/null; then
    kubectl get pods -n qa 2> /dev/null
    echo "Error: $BAD pod(s) still CrashLooping/Error in qa"
    exit 1
fi

echo "Success: no CrashLoopBackOff pods remain in qa"
exit 0
