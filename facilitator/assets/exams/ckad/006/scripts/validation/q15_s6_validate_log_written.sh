#!/bin/bash

# Validate app.log is actually being written - cat it from inside the pod

LOG=$(kubectl exec log-adapter -n logadapter -c app -- cat /logs/app.log 2>/dev/null || true)
[ -z "$LOG" ] && LOG=$(kubectl exec log-adapter -n logadapter -c adapter -- cat /logs/app.log 2>/dev/null || true)

if [ -n "$LOG" ]; then
    echo "Success: /logs/app.log is being written (shared emptyDir works)"
    exit 0
else
    echo "Error: /logs/app.log is empty or unreadable inside log-adapter"
    exit 1
fi
