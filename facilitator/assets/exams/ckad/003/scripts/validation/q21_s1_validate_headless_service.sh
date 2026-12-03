#!/bin/bash

# Validate the headless service
if ! kubectl get service savings-headless -n savings &> /dev/null; then
    echo "Error: Service 'savings-headless' missing in namespace 'savings'"
    exit 1
fi
CLUSTER_IP=$(kubectl get service savings-headless -n savings -o jsonpath='{.spec.clusterIP}' 2>/dev/null)
if [ "$CLUSTER_IP" = "None" ]; then
    echo "Success: headless service (clusterIP None)"
    exit 0
else
    echo "Error: service clusterIP is $CLUSTER_IP (expected None)"
    exit 1
fi
