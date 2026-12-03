#!/bin/bash

# Validate Q6 check 7: within ~90s three pods are Ready and carry env=prod

if ! kubectl get deployment prod-web -n q06 > /dev/null 2>&1; then
    if ! kubectl kustomize /opt/course/6/overlays/prod > /dev/null 2>&1; then
        echo "Error: Deployment prod-web not found in q06 - kubectl kustomize /opt/course/6/overlays/prod still fails, fix the overlay first"
        exit 1
    fi
    echo "Error: Deployment prod-web not found in namespace q06 - did you run kubectl apply -k /opt/course/6/overlays/prod?"
    exit 1
fi

READY=0
for i in $(seq 1 45); do
    READY=$(kubectl get deployment prod-web -n q06 -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
    READY=${READY:-0}
    [ "$READY" = "3" ] && break
    sleep 2
done

if [ "$READY" != "3" ]; then
    echo "Error: prod-web has $READY ready replicas after 90s (expected 3)"
    exit 1
fi

PODS=$(kubectl get pods -n q06 -l app=web -o jsonpath='{range .items[*]}{.status.phase}{" "}{.metadata.labels.env}{"\n"}{end}' 2>/dev/null)
RUNNING_PROD=$(printf '%s\n' "$PODS" | grep -c '^Running prod$')

if [ "$RUNNING_PROD" = "3" ]; then
    echo "Success: 3 pods are Ready and all carry env=prod"
    exit 0
fi

echo "Error: only $RUNNING_PROD of 3 pods are Running with env=prod - the label must reach the pod template (commonLabels)"
exit 1
