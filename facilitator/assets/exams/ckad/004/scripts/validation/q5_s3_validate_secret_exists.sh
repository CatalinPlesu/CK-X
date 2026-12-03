#!/bin/bash

# Validate a hashed forge-secret secret was generated

SECRET_NAME=$(kubectl get secrets -n temper -o name 2>/dev/null | grep '^secret/forge-secret-' | head -1 | cut -d/ -f2)

if [ -n "$SECRET_NAME" ]; then
    echo "Success: generated Secret $SECRET_NAME exists"
    exit 0
else
    echo "Error: no generated forge-secret-<hash> Secret found in temper"
    exit 1
fi
