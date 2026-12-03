#!/bin/bash

# Validate the generated secret carries the password literal

SECRET_NAME=$(kubectl get secrets -n temper -o name 2>/dev/null | grep '^secret/forge-secret-' | head -1 | cut -d/ -f2)

if [ -z "$SECRET_NAME" ]; then
    echo "Error: no generated forge-secret Secret found"
    exit 1
fi

PW=$(kubectl get secret "$SECRET_NAME" -n temper -o jsonpath='{.data.password}' 2>/dev/null | base64 -d 2>/dev/null)

if [ "$PW" = "forgepass" ]; then
    echo "Success: Secret password decodes to forgepass"
    exit 0
else
    echo "Error: Secret password decodes to '$PW' (expected forgepass)"
    exit 1
fi
