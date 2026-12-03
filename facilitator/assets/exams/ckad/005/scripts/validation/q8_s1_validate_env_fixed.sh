#!/bin/bash

# Validate the container spec now defines env MISSING_CONFIG=ready

ENVVAL=$(kubectl get deployment capsize-agent -n capsize -o jsonpath='{.spec.template.spec.containers[*].env[?(@.name=="MISSING_CONFIG")].value}' 2>/dev/null)

# Fallback: check the pods too, in case the deployment was recreated under the same name
if [ "$ENVVAL" != "ready" ]; then
    ENVVAL=$(kubectl get pods -n capsize -l app=capsize-agent -o jsonpath='{.items[*].spec.containers[*].env[?(@.name=="MISSING_CONFIG")].value}' 2>/dev/null)
fi

if [ "$ENVVAL" = "ready" ]; then
    echo "Success: container env MISSING_CONFIG is set to ready"
    exit 0
else
    echo "Error: env MISSING_CONFIG=ready not found on the container (found: $ENVVAL)"
    exit 1
fi
