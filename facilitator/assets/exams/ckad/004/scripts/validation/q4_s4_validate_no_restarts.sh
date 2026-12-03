#!/bin/bash

# Validate the pod was replaced with a corrected manifest, not left crashing

RESTARTS=$(kubectl get pod quench-agent -n quench -o jsonpath='{.status.containerStatuses[0].restartCount}' 2>/dev/null)

if [ -n "$RESTARTS" ] && [ "$RESTARTS" = "0" ]; then
    echo "Success: pod has 0 restarts"
    exit 0
else
    echo "Error: pod has $RESTARTS restart(s); the crashing pod was never replaced"
    exit 1
fi
