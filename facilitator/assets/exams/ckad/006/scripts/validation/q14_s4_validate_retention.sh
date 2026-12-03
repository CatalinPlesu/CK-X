#!/bin/bash

# Validate daily-backup's spec.retention (never .status - no controller exists)
# Fully-qualified resource name: another CRD shares the singular 'backup'.

if ! kubectl get backups.stable.example.com daily-backup -n backup-ns &> /dev/null; then
    echo "Error: Backup 'daily-backup' does not exist in namespace backup-ns"
    exit 1
fi

RETENTION=$(kubectl get backups.stable.example.com daily-backup -n backup-ns -o jsonpath='{.spec.retention}' 2>/dev/null)

if [ "$RETENTION" = "7" ]; then
    echo "Success: daily-backup spec.retention is 7"
    exit 0
else
    echo "Error: daily-backup spec.retention is '$RETENTION' (expected 7)"
    exit 1
fi
