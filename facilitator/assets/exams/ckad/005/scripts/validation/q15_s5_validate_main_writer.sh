#!/bin/bash

# Validate the main container mounts log-vol AND its command writes into the mount path
MOUNTS=$(kubectl get pod skiff-processor -n skiff -o jsonpath='{.spec.containers[?(@.name=="main")].volumeMounts[*].name}' 2>/dev/null)
CMD=$(kubectl get pod skiff-processor -n skiff -o jsonpath='{.spec.containers[?(@.name=="main")].command[*]}' 2>/dev/null)
ARGS=$(kubectl get pod skiff-processor -n skiff -o jsonpath='{.spec.containers[?(@.name=="main")].args[*]}' 2>/dev/null)
FULL_CMD="$CMD $ARGS"

if [[ "$MOUNTS" == *"log-vol"* && "$FULL_CMD" == *"/var/log/skiff"* && "$FULL_CMD" == *"sleep"* ]]; then
    echo "Success: main container mounts 'log-vol' and its command writes to /var/log/skiff"
    exit 0
else
    echo "Error: main must mount 'log-vol' (got: $MOUNTS) and run a recurring writer into /var/log/skiff (got command: $FULL_CMD)"
    exit 1
fi
