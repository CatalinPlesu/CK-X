#!/bin/bash

# Validate the selector
SELECTOR=$(kubectl get service savings-headless -n savings -o jsonpath='{.spec.selector.app}' 2>/dev/null)
if [ "$SELECTOR" = "savings-api" ]; then
    echo "Success: selector app=savings-api"
    exit 0
else
    echo "Error: selector is '$SELECTOR' (expected savings-api)"
    exit 1
fi
