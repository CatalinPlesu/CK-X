#!/bin/bash

# Validate the Backup custom resource daily-backup exists in backup-ns.
# Fully-qualified resource name: another CRD (backups.ckad.example.com) shares
# the singular 'backup', so the bare name would resolve to the wrong group.

if kubectl get backups.stable.example.com daily-backup -n backup-ns &> /dev/null; then
    echo "Success: Backup 'daily-backup' exists in namespace backup-ns"
    exit 0
else
    echo "Error: Backup 'daily-backup' does not exist in namespace backup-ns"
    exit 1
fi
