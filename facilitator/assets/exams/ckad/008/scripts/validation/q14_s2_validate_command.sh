#!/bin/bash

# Validate the payments deployment runs the fixed command.

if ! kubectl get deployment payments -n qa > /dev/null 2>&1; then
    echo "Error: Deployment payments does not exist in namespace qa"
    exit 1
fi

CMD=$(kubectl get deployment payments -n qa -o jsonpath='{.spec.template.spec.containers[0].command[*]}' 2> /dev/null)
if [ "$CMD" != "sh -c sleep 3600" ]; then
    echo "Error: payments container command is '$CMD', expected 'sh -c sleep 3600'"
    exit 1
fi

echo "Success: payments runs sh -c 'sleep 3600'"
exit 0
