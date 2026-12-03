#!/bin/bash

# Validate Q7 check 4: container web carries env LOG=debug added via the patch

if ! kubectl get deployment web -n q07 > /dev/null 2>&1; then
    if ! kubectl kustomize /opt/course/7 > /dev/null 2>&1; then
        echo "Error: Deployment web not found in q07 - kubectl kustomize /opt/course/7 still fails, repair the kustomization first"
        exit 1
    fi
    echo "Error: Deployment web not found in namespace q07 - did you run kubectl apply -k /opt/course/7?"
    exit 1
fi

LOG_VALUE=$(kubectl get deployment web -n q07 -o jsonpath='{.spec.template.spec.containers[?(@.name=="web")].env[?(@.name=="LOG")].value}' 2>/dev/null)

if [ "$LOG_VALUE" = "debug" ]; then
    echo "Success: container web has env LOG=debug (the patch now matches Deployment web)"
    exit 0
fi

echo "Error: container web env LOG='$LOG_VALUE' (expected debug - the patch still targets a Deployment name that does not exist)"
exit 1
