#!/bin/bash

# Validate the deployment is back to 1 replica
DEPLOY=$(kubectl get deployment -n bounty -l "app.kubernetes.io/instance=bounty-app" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ -z "$DEPLOY" ]; then
    echo "Error: no deployment found for release 'bounty-app'"
    exit 1
fi
REPLICAS=$(kubectl get deployment "$DEPLOY" -n bounty -o jsonpath='{.spec.replicas}' 2>/dev/null)
if [ "$REPLICAS" = "1" ]; then
    echo "Success: rolled back to 1 replica"
    exit 0
else
    echo "Error: deployment has $REPLICAS replicas (rollback not done)"
    exit 1
fi
