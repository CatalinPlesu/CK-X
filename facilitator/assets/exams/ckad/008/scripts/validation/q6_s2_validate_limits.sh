#!/bin/bash

# Validate backoffLimit and activeDeadlineSeconds.

B=$(kubectl get job batcher -n q06 -o jsonpath='{.spec.backoffLimit}' 2> /dev/null)
D=$(kubectl get job batcher -n q06 -o jsonpath='{.spec.activeDeadlineSeconds}' 2> /dev/null)

if [ "$B" != "2" ] || [ "$D" != "300" ]; then
    echo "Error: Job batcher has backoffLimit=$B activeDeadlineSeconds=$D, expected 2/300"
    exit 1
fi

echo "Success: Job batcher has backoffLimit 2 and activeDeadlineSeconds 300"
exit 0
