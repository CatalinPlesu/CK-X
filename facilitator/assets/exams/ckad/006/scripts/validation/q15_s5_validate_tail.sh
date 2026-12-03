#!/bin/bash

# Validate the adapter container's command tails /logs/app.log
# (grep command + args for tail AND /logs/app.log)

CMD=$(kubectl get pod log-adapter -n logadapter -o jsonpath='{.spec.containers[?(@.name=="adapter")].command[*]}' 2>/dev/null)
ARGS=$(kubectl get pod log-adapter -n logadapter -o jsonpath='{.spec.containers[?(@.name=="adapter")].args[*]}' 2>/dev/null)
FULL_CMD="$CMD $ARGS"

if echo "$FULL_CMD" | grep -q 'tail' && echo "$FULL_CMD" | grep -q '/logs/app.log'; then
    echo "Success: adapter command tails /logs/app.log"
    exit 0
else
    echo "Error: adapter command is not 'tail -f /logs/app.log' (got command: $FULL_CMD)"
    exit 1
fi
