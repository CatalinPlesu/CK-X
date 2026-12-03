#!/bin/bash

# Validate history limits
OK=$(kubectl get cronjob treasure-backup -n treasure -o jsonpath='{.spec.successfulJobsHistoryLimit}' 2>/dev/null)
FAIL=$(kubectl get cronjob treasure-backup -n treasure -o jsonpath='{.spec.failedJobsHistoryLimit}' 2>/dev/null)
if [ "$OK" = "3" ] && [ "$FAIL" = "1" ]; then
    echo "Success: successfulJobsHistoryLimit=3 and failedJobsHistoryLimit=1"
    exit 0
else
    echo "Error: history limits incorrect (got $OK / $FAIL)"
    exit 1
fi
