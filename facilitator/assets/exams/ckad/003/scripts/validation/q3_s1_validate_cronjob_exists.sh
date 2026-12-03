#!/bin/bash

# Validate the CronJob 'treasure-backup' exists
if kubectl get cronjob treasure-backup -n treasure &> /dev/null; then
    echo "Success: CronJob 'treasure-backup' exists in namespace 'treasure'"
    exit 0
else
    echo "Error: CronJob 'treasure-backup' does not exist in namespace 'treasure'"
    exit 1
fi
