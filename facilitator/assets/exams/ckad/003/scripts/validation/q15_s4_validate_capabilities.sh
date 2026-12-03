#!/bin/bash

# Validate capabilities
DROP=$(kubectl get pod jewel-pod -n jewel -o jsonpath='{.spec.containers[0].securityContext.capabilities.drop}' 2>/dev/null)
ADD=$(kubectl get pod jewel-pod -n jewel -o jsonpath='{.spec.containers[0].securityContext.capabilities.add}' 2>/dev/null)
if [[ "$DROP" == *"ALL"* && "$ADD" == *"NET_BIND_SERVICE"* ]]; then
    echo "Success: capabilities drop ALL and add NET_BIND_SERVICE"
    exit 0
else
    echo "Error: capabilities incorrect (drop: $DROP / add: $ADD)"
    exit 1
fi
