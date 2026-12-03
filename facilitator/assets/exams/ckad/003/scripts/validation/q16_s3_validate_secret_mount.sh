#!/bin/bash

# Validate the secret mount
MOUNTS=$(kubectl get pod crown-app -n crown -o jsonpath='{.spec.containers[0].volumeMounts}' 2>/dev/null)
VOLUMES=$(kubectl get pod crown-app -n crown -o jsonpath='{.spec.volumes}' 2>/dev/null)
if [[ "$MOUNTS" == *"/etc/creds"* && "$VOLUMES" == *"crown-cred"* ]]; then
    echo "Success: Secret mounted at /etc/creds"
    exit 0
else
    echo "Error: secret mount incorrect"
    exit 1
fi
