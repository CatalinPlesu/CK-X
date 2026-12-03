#!/bin/bash

# Validate the deployment is available with 2 replicas.

sleep 15

if ! kubectl -n q12 wait --for=condition=available deployment/lockdown --timeout=120s > /dev/null 2>&1; then
    kubectl get pods -n q12 2> /dev/null
    echo "Error: deployment lockdown never became available (readOnlyRootFilesystem breaking the app?)"
    exit 1
fi

READY=$(kubectl get deployment lockdown -n q12 -o jsonpath='{.status.readyReplicas}' 2> /dev/null)
if [ "${READY:-0}" -lt 2 ] 2> /dev/null; then
    echo "Error: lockdown has $READY ready replicas, expected 2"
    exit 1
fi

echo "Success: lockdown is available with 2 replicas"
exit 0
