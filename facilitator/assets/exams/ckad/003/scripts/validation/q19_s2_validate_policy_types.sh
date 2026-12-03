#!/bin/bash

# Validate policyTypes
TYPES=$(kubectl get networkpolicy ledger-egress -n ledger -o jsonpath='{.spec.policyTypes}' 2>/dev/null)
if [[ "$TYPES" == *"Egress"* ]]; then
    echo "Success: policyTypes includes Egress"
    exit 0
else
    echo "Error: policyTypes is '$TYPES' (must include Egress)"
    exit 1
fi
