#!/bin/bash

# Validate the generated Secret
SECRET=$(kubectl get secret -n coin -o name 2>/dev/null | grep 'secret/app-secret-prod' | head -1 | sed 's|secret/||')
if [ -n "$SECRET" ]; then
    echo "Success: generated Secret $SECRET exists"
    exit 0
else
    echo "Error: no generated Secret (app-secret-prod-*) found in namespace 'coin'"
    exit 1
fi
