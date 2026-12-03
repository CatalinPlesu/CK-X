#!/bin/bash

# Validate the payments deployment recovered cleanly.

sleep 15

if ! kubectl -n qa wait --for=condition=available deployment/payments --timeout=120s > /dev/null 2>&1; then
    kubectl get pods -n qa 2> /dev/null
    echo "Error: deployment payments never became available"
    exit 1
fi

RESTARTS=$(kubectl get pods -n qa -l app=payments -o jsonpath='{range .items[*]}{.status.containerStatuses[0].restartCount}{"\n"}{end}' 2> /dev/null | awk '$1 > 0{c++} END{print c+0}')
if [ "${RESTARTS}" -gt 0 ] 2> /dev/null; then
    echo "Error: payments pods still show $RESTARTS restart(s) - the fix did not take effect cleanly"
    exit 1
fi

echo "Success: payments is available with no restarts on its current pods"
exit 0
