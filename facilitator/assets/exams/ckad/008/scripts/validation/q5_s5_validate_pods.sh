#!/bin/bash

# Validate three Ready prod pods carrying env=prod.

sleep 20

READY=$(kubectl get pods -n q05 -l app=web --no-headers 2> /dev/null | grep -c "Running")
ENVD=$(kubectl get pods -n q05 -l app=web -o jsonpath='{range .items[*]}{.metadata.labels.env}{"\n"}{end}' 2> /dev/null | grep -c "^prod$")

if [ "${READY:-0}" -lt 3 ]; then
    kubectl get pods -n q05 2> /dev/null
    echo "Error: only $READY/3 prod pods are Running"
    exit 1
fi
if [ "${ENVD:-0}" -lt 3 ]; then
    echo "Error: pods do not all carry env=prod"
    exit 1
fi

echo "Success: three prod pods are Running and labeled env=prod"
exit 0
