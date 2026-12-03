#!/bin/bash

# Validate the job reached Complete with 5 succeeded items.

sleep 45

S=$(kubectl get job batcher -n q06 -o jsonpath='{.status.succeeded}' 2> /dev/null)
COND=$(kubectl -n q06 get job batcher -o jsonpath='{.status.conditions[?(@.type=="Complete")].status}' 2> /dev/null)

if [ "${S:-0}" -lt 5 ] 2> /dev/null; then
    kubectl get job batcher -n q06 2> /dev/null
    echo "Error: Job batcher has $S succeeded item(s), expected 5"
    exit 1
fi
if [ "$COND" != "True" ]; then
    echo "Error: Job batcher has not reached the Complete condition"
    exit 1
fi

echo "Success: Job batcher is Complete with 5 succeeded items"
exit 0
