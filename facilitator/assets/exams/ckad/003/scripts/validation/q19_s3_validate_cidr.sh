#!/bin/bash

# Validate the cidr
CIDR=$(kubectl get networkpolicy ledger-egress -n ledger -o jsonpath='{.spec.egress[0].to[0].ipBlock.cidr}' 2>/dev/null)
if [ "$CIDR" = "10.0.0.0/8" ]; then
    echo "Success: ipBlock cidr is 10.0.0.0/8"
    exit 0
else
    echo "Error: ipBlock cidr is '$CIDR' (expected 10.0.0.0/8)"
    exit 1
fi
