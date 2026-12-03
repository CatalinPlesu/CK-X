#!/bin/bash

# Validate the host
HOST=$(kubectl get ingress purse-ing -n purse -o jsonpath='{.spec.rules[0].host}' 2>/dev/null)
if [ "$HOST" = "purse.example.com" ]; then
    echo "Success: host is purse.example.com"
    exit 0
else
    echo "Error: host is '$HOST' (expected purse.example.com)"
    exit 1
fi
