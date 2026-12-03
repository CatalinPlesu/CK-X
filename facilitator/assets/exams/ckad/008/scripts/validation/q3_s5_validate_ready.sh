#!/bin/bash

# Validate the recreated pod is Running, all containers ready, init done.

PHASE=$(kubectl get pod web -n q03 -o jsonpath='{.status.phase}' 2> /dev/null)
if [ "$PHASE" != "Running" ]; then
    echo "Error: pod web is in phase '$PHASE', expected Running"
    exit 1
fi

READY=$(kubectl get pod web -n q03 -o jsonpath='{.status.containerStatuses[?(@.name=="web")].ready}' 2> /dev/null)
LOGRDY=$(kubectl get pod web -n q03 -o jsonpath='{.status.containerStatuses[?(@.name=="logger")].ready}' 2> /dev/null)
INITSTATE=$(kubectl get pod web -n q03 -o jsonpath='{.status.initContainerStatuses[?(@.name=="init-html")].state.terminated.reason}' 2> /dev/null)

if [ "$READY" != "true" ] || [ "$LOGRDY" != "true" ]; then
    echo "Error: containers not ready (web=$READY logger=$LOGRDY)"
    exit 1
fi
if [ "$INITSTATE" != "Completed" ]; then
    echo "Error: init container init-html has not completed (state: '$INITSTATE')"
    exit 1
fi

echo "Success: pod web is Running with all containers ready and the init container completed"
exit 0
