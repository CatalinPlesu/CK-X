#!/bin/bash

# Validate the configmap landed in the right namespace

if kubectl get configmap crucible-config -n crucible &> /dev/null; then
    echo "Success: ConfigMap crucible-config is in namespace crucible"
    exit 0
else
    echo "Error: ConfigMap crucible-config not found in namespace crucible"
    exit 1
fi
