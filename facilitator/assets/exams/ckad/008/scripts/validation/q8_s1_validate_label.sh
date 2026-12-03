#!/bin/bash

# Validate the node label disk=fast.

NODE=$(kubectl get nodes --no-headers 2> /dev/null | awk '/Ready/{print $1; exit}')
LB=$(kubectl get node "$NODE" -o jsonpath='{.metadata.labels.disk}' 2> /dev/null)
if [ "$LB" != "fast" ]; then
    echo "Error: node $NODE has no label disk=fast"
    exit 1
fi

echo "Success: node $NODE is labeled disk=fast"
exit 0
