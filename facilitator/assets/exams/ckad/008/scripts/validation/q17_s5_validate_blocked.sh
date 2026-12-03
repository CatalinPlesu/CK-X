#!/bin/bash

# Validate LIVE: blocked-client cannot reach the api service.

if ! kubectl get pod blocked-client -n q17 > /dev/null 2>&1; then
    echo "Error: pod blocked-client does not exist in namespace q17"
    exit 1
fi
if ! kubectl get service api -n q17 > /dev/null 2>&1; then
    echo "Error: Service api does not exist in namespace q17"
    exit 1
fi

sleep 10

if kubectl exec blocked-client -n q17 -- wget -q -T 5 -O- http://api > /dev/null 2>&1; then
    echo "Error: blocked-client (access=denied) REACHED http://api - the deny policy is not enforced"
    exit 1
fi

echo "Success: blocked-client is denied by the policy"
exit 0
