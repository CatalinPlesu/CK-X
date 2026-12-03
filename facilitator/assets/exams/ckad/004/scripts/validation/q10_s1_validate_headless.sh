#!/bin/bash

# Validate the headless service

if ! kubectl get service ledger-headless -n foundry &> /dev/null; then
    echo "Error: Service 'ledger-headless' does not exist in namespace foundry"
    exit 1
fi

CIP=$(kubectl get service ledger-headless -n foundry -o jsonpath='{.spec.clusterIP}' 2>/dev/null)

if [ "$CIP" = "None" ]; then
    echo "Success: ledger-headless is headless (clusterIP None)"
    exit 0
else
    echo "Error: clusterIP is '$CIP' (expected None)"
    exit 1
fi
