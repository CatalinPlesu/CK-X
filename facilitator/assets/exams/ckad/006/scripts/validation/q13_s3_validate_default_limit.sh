#!/bin/bash

# Validate the LimitRange injects a default limit of cpu 500m for Containers

DEF_CPU=$(kubectl get limitrange quota-limits -n quota-ns -o jsonpath='{.spec.limits[?(@.type=="Container")].default.cpu}' 2>/dev/null)
[ -z "$DEF_CPU" ] && DEF_CPU=$(kubectl get limitrange quota-limits -n quota-ns -o jsonpath='{.spec.limits[0].default.cpu}' 2>/dev/null)

if [ "$DEF_CPU" = "500m" ]; then
    echo "Success: default.cpu is 500m"
    exit 0
else
    echo "Error: default.cpu is '$DEF_CPU' (expected 500m)"
    exit 1
fi
