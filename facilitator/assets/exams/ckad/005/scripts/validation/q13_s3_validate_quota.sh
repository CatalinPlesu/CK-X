#!/bin/bash

# Validate the ResourceQuota
if kubectl get resourcequota dockyard-quota -n dockyard &> /dev/null; then
    echo "Success: ResourceQuota 'dockyard-quota' exists in namespace 'dockyard'"
    exit 0
else
    echo "Error: ResourceQuota 'dockyard-quota' missing in namespace 'dockyard'"
    exit 1
fi
