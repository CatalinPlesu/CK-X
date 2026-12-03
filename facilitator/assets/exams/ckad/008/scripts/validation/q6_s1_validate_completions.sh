#!/bin/bash

# Validate Job batcher completions/parallelism.

if ! kubectl get job batcher -n q06 > /dev/null 2>&1; then
    echo "Error: Job batcher does not exist in namespace q06"
    exit 1
fi

C=$(kubectl get job batcher -n q06 -o jsonpath='{.spec.completions}' 2> /dev/null)
P=$(kubectl get job batcher -n q06 -o jsonpath='{.spec.parallelism}' 2> /dev/null)

if [ "$C" != "5" ] || [ "$P" != "2" ]; then
    echo "Error: Job batcher has completions=$C parallelism=$P, expected 5/2"
    exit 1
fi

echo "Success: Job batcher has completions 5 and parallelism 2"
exit 0
