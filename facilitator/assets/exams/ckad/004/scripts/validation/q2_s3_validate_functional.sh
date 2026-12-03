#!/bin/bash

# Functional check: the client pod must reach the service through the policies

if ! kubectl exec net-client -n anvil -- wget -q -T 8 -O /dev/null http://api-svc:80 2>/dev/null; then
    echo "Error: net-client cannot reach api-svc (policies block it or are wrong)"
    exit 1
fi

echo "Success: net-client reaches api-svc through the policies"
exit 0
