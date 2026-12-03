#!/bin/bash

# Validate the pre-installed CRD backups.stable.example.com exists (cluster-scoped - no -n)

if kubectl get crd backups.stable.example.com &> /dev/null; then
    echo "Success: CRD backups.stable.example.com is installed on the cluster"
    exit 0
else
    echo "Error: CRD backups.stable.example.com is not installed"
    exit 1
fi
