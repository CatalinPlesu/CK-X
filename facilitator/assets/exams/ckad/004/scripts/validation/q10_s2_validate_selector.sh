#!/bin/bash

# Validate the service selector

SEL=$(kubectl get service ledger-headless -n foundry -o jsonpath='{.spec.selector.app}' 2>/dev/null)

if [ "$SEL" = "ledger-api" ]; then
    echo "Success: Service selects app=ledger-api"
    exit 0
else
    echo "Error: Service selector app is '$SEL' (expected ledger-api)"
    exit 1
fi
