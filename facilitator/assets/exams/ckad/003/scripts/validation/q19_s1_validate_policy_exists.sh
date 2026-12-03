#!/bin/bash

# Validate the policy exists
if kubectl get networkpolicy ledger-egress -n ledger &> /dev/null; then
    echo "Success: NetworkPolicy 'ledger-egress' exists in namespace 'ledger'"
    exit 0
else
    echo "Error: NetworkPolicy 'ledger-egress' missing in namespace 'ledger'"
    exit 1
fi
