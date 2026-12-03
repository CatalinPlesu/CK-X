#!/bin/bash

# Validate the pod uses an emptyDir volume (no hostPath, no PVC).

if ! kubectl get pod web -n q03 -o jsonpath='{.spec.volumes[*].emptyDir}' | grep -q "{}"; then
    echo "Error: pod web has no emptyDir volume"
    exit 1
fi

if kubectl get pod web -n q03 -o jsonpath='{.spec.volumes[*].hostPath}' 2> /dev/null | grep -q "path"; then
    echo "Error: pod web uses a hostPath volume - the task requires emptyDir"
    exit 1
fi

if kubectl get pod web -n q03 -o jsonpath='{.spec.volumes[*].persistentVolumeClaim}' 2> /dev/null | grep -q "claimName"; then
    echo "Error: pod web uses a PVC - the task requires emptyDir"
    exit 1
fi

echo "Success: pod web uses an emptyDir volume"
exit 0
