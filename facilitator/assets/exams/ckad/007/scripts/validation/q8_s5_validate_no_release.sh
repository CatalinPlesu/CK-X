#!/bin/bash

# Validate Q8 check 5: NO helm release exists in q08 and the deployment is applied

RELEASES=$(helm list -n q08 -q 2>/dev/null)
if [ -n "$RELEASES" ]; then
    echo "Error: helm release(s) found in q08: $(printf '%s' "$RELEASES" | tr '\n' ' ')- the task forbids helm install"
    exit 1
fi

if ! kubectl get deployment legacy-webchart -n q08 > /dev/null 2>&1; then
    if ! kubectl kustomize /opt/course/8 > /dev/null 2>&1; then
        echo "Error: Deployment legacy-webchart not found in q08 - kubectl kustomize /opt/course/8 still fails, fix the kustomization first"
        exit 1
    fi
    echo "Error: Deployment legacy-webchart not found in namespace q08 - did you run kubectl apply -k /opt/course/8?"
    exit 1
fi

echo "Success: no helm release exists in q08 and Deployment legacy-webchart is applied"
exit 0
