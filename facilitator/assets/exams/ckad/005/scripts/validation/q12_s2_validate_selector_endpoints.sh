#!/bin/bash

# Validate the service selector and that endpoints are populated

if ! kubectl get service beacon-headless -n lighthouse &> /dev/null; then
    echo "Error: Service 'beacon-headless' does not exist in namespace lighthouse"
    exit 1
fi

SEL=$(kubectl get service beacon-headless -n lighthouse -o jsonpath='{.spec.selector.app}' 2>/dev/null)
if [ "$SEL" != "beacon-api" ]; then
    echo "Error: Service selector app is '$SEL' (expected beacon-api)"
    exit 1
fi

# check endpoints (classic resource first, endpointslices as fallback)
ADDRS=$(kubectl get endpoints beacon-headless -n lighthouse -o jsonpath='{.subsets[*].addresses[*].ip}' 2>/dev/null)
if [ -z "$ADDRS" ]; then
    ADDRS=$(kubectl get endpointslices -n lighthouse -l kubernetes.io/service-name=beacon-headless -o jsonpath='{.items[*].endpoints[*].addresses[*]}' 2>/dev/null)
fi

if [ -n "$ADDRS" ]; then
    echo "Success: Service selects app=beacon-api with populated endpoints"
    exit 0
else
    echo "Error: no endpoints for beacon-headless (selector does not match any pod)"
    exit 1
fi
