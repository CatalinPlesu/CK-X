#!/bin/bash

# Validate the admitted pod with its exact resources.

if ! kubectl get pod fit -n q11 > /dev/null 2>&1; then
    echo "Error: pod fit does not exist in namespace q11"
    exit 1
fi

RQ=$(kubectl get pod fit -n q11 -o jsonpath='{.spec.containers[0].resources.requests.memory}' 2> /dev/null)
RL=$(kubectl get pod fit -n q11 -o jsonpath='{.spec.containers[0].resources.limits.memory}' 2> /dev/null)
if [ "$RQ" != "250Mi" ] || [ "$RL" != "500Mi" ]; then
    echo "Error: pod fit memory requests/limits are $RQ/$RL, expected 250Mi/500Mi"
    exit 1
fi

PHASE=$(kubectl get pod fit -n q11 -o jsonpath='{.status.phase}' 2> /dev/null)
if [ "$PHASE" != "Running" ]; then
    kubectl describe pod fit -n q11 2> /dev/null | tail -5
    echo "Error: pod fit is in phase '$PHASE', expected Running"
    exit 1
fi

echo "Success: pod fit is Running with requests/limits from the task"
exit 0
