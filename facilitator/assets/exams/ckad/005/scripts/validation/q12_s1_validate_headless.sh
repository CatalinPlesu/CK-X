#!/bin/bash

# Validate the headless service

if ! kubectl get service beacon-headless -n lighthouse &> /dev/null; then
    echo "Error: Service 'beacon-headless' does not exist in namespace lighthouse"
    exit 1
fi

CIP=$(kubectl get service beacon-headless -n lighthouse -o jsonpath='{.spec.clusterIP}' 2>/dev/null)

if [ "$CIP" = "None" ]; then
    echo "Success: beacon-headless is headless (clusterIP None)"
    exit 0
else
    echo "Error: clusterIP is '$CIP' (expected None)"
    exit 1
fi
