#!/bin/bash

# Validate the ingress exists
if kubectl get ingress berth-ing -n berth &> /dev/null; then
    echo "Success: Ingress 'berth-ing' exists in namespace 'berth'"
    exit 0
else
    echo "Error: Ingress 'berth-ing' missing in namespace 'berth'"
    exit 1
fi
