#!/bin/bash

# Validate the manual job completed.

sleep 30

COND=$(kubectl get job manual-tick -n q07 -o jsonpath='{.status.conditions[?(@.type=="Complete")].status}' 2> /dev/null)
if [ "$COND" != "True" ]; then
    kubectl get job manual-tick -n q07 2> /dev/null
    echo "Error: manual-tick has not completed"
    exit 1
fi

echo "Success: manual-tick completed"
exit 0
