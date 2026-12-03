#!/bin/bash

# Validate the readiness probe initial delay.

DELAY=$(kubectl get deployment api -n q13 -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.initialDelaySeconds}' 2> /dev/null)
if [ "$DELAY" != "5" ]; then
    echo "Error: readinessProbe initialDelaySeconds is '$DELAY', expected 5"
    exit 1
fi

echo "Success: readinessProbe has initialDelaySeconds 5"
exit 0
