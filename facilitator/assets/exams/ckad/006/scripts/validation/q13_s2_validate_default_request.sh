#!/bin/bash

# Validate the LimitRange injects a default request of cpu 100m for Containers

REQ_CPU=$(kubectl get limitrange quota-limits -n quota-ns -o jsonpath='{.spec.limits[?(@.type=="Container")].defaultRequest.cpu}' 2>/dev/null)
[ -z "$REQ_CPU" ] && REQ_CPU=$(kubectl get limitrange quota-limits -n quota-ns -o jsonpath='{.spec.limits[0].defaultRequest.cpu}' 2>/dev/null)

if [ "$REQ_CPU" = "100m" ]; then
    echo "Success: defaultRequest.cpu is 100m"
    exit 0
else
    echo "Error: defaultRequest.cpu is '$REQ_CPU' (expected 100m)"
    exit 1
fi
