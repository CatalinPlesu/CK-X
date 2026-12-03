#!/bin/bash

# Validate APP_MODE resolves inside the pod.

sleep 15

VAL=$(kubectl exec cm-user -n q09 -- printenv APP_MODE 2> /dev/null)
if [ "$VAL" != "maintenance" ]; then
    echo "Error: printenv APP_MODE inside cm-user returned '$VAL', expected maintenance"
    exit 1
fi

echo "Success: APP_MODE=maintenance inside the pod"
exit 0
