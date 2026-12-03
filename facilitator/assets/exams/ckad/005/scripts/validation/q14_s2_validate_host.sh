#!/bin/bash

# Validate the host - iterate ALL rules so rule order does not matter
HOSTS=$(kubectl get ingress berth-ing -n berth -o jsonpath='{range .spec.rules[*]}{.host}{"\n"}{end}' 2>/dev/null)

if echo "$HOSTS" | grep -qx "berth.example.com"; then
    echo "Success: a rule with host berth.example.com is present"
    exit 0
else
    echo "Error: no rule with host berth.example.com (got hosts: $HOSTS)"
    exit 1
fi
