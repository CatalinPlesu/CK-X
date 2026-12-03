#!/bin/bash

# Validate the ConfigMap value
CM=$(kubectl get configmap -n coin -o name 2>/dev/null | grep 'configmap/app-config-prod' | head -1 | sed 's|configmap/||')
if [ -z "$CM" ]; then
    echo "Error: no generated ConfigMap found"
    exit 1
fi
VALUE=$(kubectl get configmap "$CM" -n coin -o jsonpath='{.data.app\.properties}' 2>/dev/null)
if [ "$VALUE" = "color=blue" ]; then
    echo "Success: ConfigMap has app.properties=color=blue"
    exit 0
else
    echo "Error: ConfigMap value is '$VALUE' (expected color=blue)"
    exit 1
fi
