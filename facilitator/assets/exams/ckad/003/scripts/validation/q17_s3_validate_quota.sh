#!/bin/bash

# Validate the ResourceQuota
if kubectl get resourcequota throne-quota -n throne &> /dev/null; then
    echo "Success: ResourceQuota 'throne-quota' exists in namespace 'throne'"
    exit 0
else
    echo "Error: ResourceQuota 'throne-quota' missing in namespace 'throne'"
    exit 1
fi
