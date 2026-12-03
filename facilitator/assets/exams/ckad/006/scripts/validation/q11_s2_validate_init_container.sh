#!/bin/bash

# Validate the Job pod template declares an init container named init-wait

if ! kubectl get job data-processor -n initjob &> /dev/null; then
    echo "Error: Job 'data-processor' does not exist in namespace initjob"
    exit 1
fi

NAMES=$(kubectl get job data-processor -n initjob -o jsonpath='{.spec.template.spec.initContainers[*].name}' 2>/dev/null)

if echo "$NAMES" | grep -qw 'init-wait'; then
    echo "Success: pod template declares init container 'init-wait'"
    exit 0
else
    echo "Error: no init container named 'init-wait' in the pod template (got: '$NAMES')"
    exit 1
fi
