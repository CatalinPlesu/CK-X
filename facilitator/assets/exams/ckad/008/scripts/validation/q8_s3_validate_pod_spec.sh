#!/bin/bash

# Validate pod t-pod toleration + nodeSelector.

if ! kubectl get pod t-pod -n q08 > /dev/null 2>&1; then
    echo "Error: pod t-pod does not exist in namespace q08"
    exit 1
fi

TOL=$(kubectl get pod t-pod -n q08 -o jsonpath='{.spec.tolerations[*].key}' 2> /dev/null)
if ! printf '%s' "$TOL" | grep -q "^tier$"; then
    echo "Error: pod t-pod does not tolerate the tier taint"
    exit 1
fi

SEL=$(kubectl get pod t-pod -n q08 -o jsonpath='{.spec.nodeSelector.disk}' 2> /dev/null)
if [ "$SEL" != "fast" ]; then
    echo "Error: pod t-pod has no nodeSelector disk=fast"
    exit 1
fi

echo "Success: t-pod tolerates the tier taint and selects disk=fast"
exit 0
