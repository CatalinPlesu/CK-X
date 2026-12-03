#!/bin/bash

# Validate daily-backup's spec.schedule (never .status - no controller exists)
# Fully-qualified resource name: another CRD shares the singular 'backup'.

if ! kubectl get backups.stable.example.com daily-backup -n backup-ns &> /dev/null; then
    echo "Error: Backup 'daily-backup' does not exist in namespace backup-ns"
    exit 1
fi

SCHEDULE=$(kubectl get backups.stable.example.com daily-backup -n backup-ns -o jsonpath='{.spec.schedule}' 2>/dev/null)

if [ "$SCHEDULE" = "0 2 * * *" ]; then
    echo "Success: daily-backup spec.schedule is '0 2 * * *'"
    exit 0
else
    echo "Error: daily-backup spec.schedule is '$SCHEDULE' (expected '0 2 * * *')"
    exit 1
fi
