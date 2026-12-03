#!/bin/bash

# Validate the Secret value
SECRET=$(kubectl get secret -n coin -o name 2>/dev/null | grep 'secret/app-secret-prod' | head -1 | sed 's|secret/||')
if [ -z "$SECRET" ]; then
    echo "Error: no generated Secret found"
    exit 1
fi
PASSWORD=$(kubectl get secret "$SECRET" -n coin -o jsonpath='{.data.password}' 2>/dev/null | base64 -d 2>/dev/null)
if [ "$PASSWORD" = "coinsecret" ]; then
    echo "Success: Secret has password=coinsecret"
    exit 0
else
    echo "Error: Secret value incorrect"
    exit 1
fi
