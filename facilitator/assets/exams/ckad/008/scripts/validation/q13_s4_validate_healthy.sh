#!/bin/bash

# Validate the deployment recovered: available, pods Ready, no restarts.

sleep 15

if ! kubectl -n q13 wait --for=condition=available deployment/api --timeout=120s > /dev/null 2>&1; then
    kubectl get pods -n q13 2> /dev/null
    echo "Error: deployment api never became available"
    exit 1
fi

RESTARTS=$(kubectl get pods -n q13 -l app=api -o jsonpath='{range .items[*]}{.status.containerStatuses[0].restartCount}{"\n"}{end}' 2> /dev/null | awk '$1 > 0{c++} END{print c+0}')
if [ "${RESTARTS}" -gt 0 ] 2> /dev/null; then
    echo "Error: $RESTARTS api pod(s) have container restarts"
    exit 1
fi

echo "Success: api is available and its pods have no restarts"
exit 0
