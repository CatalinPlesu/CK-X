#!/bin/bash

# Validate the schedule
SCHEDULE=$(kubectl get cronjob treasure-backup -n treasure -o jsonpath='{.spec.schedule}' 2>/dev/null)
if [ "$SCHEDULE" = "*/5 * * * *" ]; then
    echo "Success: schedule is */5 * * * *"
    exit 0
else
    echo "Error: schedule is '$SCHEDULE' (expected */5 * * * *)"
    exit 1
fi
