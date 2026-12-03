#!/bin/bash

# Validate the except list
EXCEPT=$(kubectl get networkpolicy ledger-egress -n ledger -o jsonpath='{.spec.egress[0].to[0].ipBlock.except}' 2>/dev/null)
if [[ "$EXCEPT" == *"10.0.0.0/16"* ]]; then
    echo "Success: ipBlock except includes 10.0.0.0/16"
    exit 0
else
    echo "Error: ipBlock except missing 10.0.0.0/16 (got '$EXCEPT')"
    exit 1
fi
