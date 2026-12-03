#!/bin/bash

# Validate the ingress exists
if kubectl get ingress purse-ing -n purse &> /dev/null; then
    echo "Success: Ingress 'purse-ing' exists in namespace 'purse'"
    exit 0
else
    echo "Error: Ingress 'purse-ing' missing in namespace 'purse'"
    exit 1
fi
