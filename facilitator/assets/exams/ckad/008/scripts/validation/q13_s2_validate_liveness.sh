#!/bin/bash

# Validate the liveness probe: exec ls / with tuned timings.

TYPE=$(kubectl get deployment api -n q13 -o jsonpath='{.spec.template.spec.containers[0].livenessProbe.exec.command[0]}' 2> /dev/null)
ARG=$(kubectl get deployment api -n q13 -o jsonpath='{.spec.template.spec.containers[0].livenessProbe.exec.command[1]}' 2> /dev/null)
DELAY=$(kubectl get deployment api -n q13 -o jsonpath='{.spec.template.spec.containers[0].livenessProbe.initialDelaySeconds}' 2> /dev/null)
PERIOD=$(kubectl get deployment api -n q13 -o jsonpath='{.spec.template.spec.containers[0].livenessProbe.periodSeconds}' 2> /dev/null)

if [ "$TYPE" != "ls" ] || [ "$ARG" != "/" ]; then
    echo "Error: livenessProbe must be an exec probe running 'ls /' (found: $TYPE $ARG)"
    exit 1
fi
if [ "$DELAY" != "5" ] || [ "$PERIOD" != "5" ]; then
    echo "Error: livenessProbe timings are initialDelay=$DELAY period=$PERIOD, expected 5/5"
    exit 1
fi

echo "Success: livenessProbe exec 'ls /' with initialDelay 5 and period 5"
exit 0
