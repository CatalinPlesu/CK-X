#!/bin/bash

# Validate the endpoints for db-svc list BOTH StatefulSet pod IPs

IPS=$(kubectl get endpoints db-svc -n headless -o jsonpath='{.subsets[*].addresses[*].ip}' 2>/dev/null)

if [ -z "$IPS" ]; then
    # Endpoints is deprecated on newer clusters - fall back to EndpointSlices
    IPS=$(kubectl get endpointslices -n headless -l kubernetes.io/service-name=db-svc -o jsonpath='{.items[*].endpoints[*].addresses[*]}' 2>/dev/null)
fi

UNIQ=$(printf '%s\n' $IPS | grep -E '^[0-9]+\.' | sort -u | wc -l)

if [ "$UNIQ" -ge 2 ]; then
    echo "Success: db-svc lists $UNIQ distinct endpoint IPs (both db-ss pods)"
    exit 0
else
    echo "Error: db-svc has $UNIQ distinct endpoint IP(s) (expected both db-ss pods)"
    exit 1
fi
