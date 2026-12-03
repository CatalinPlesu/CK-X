#!/bin/bash

# Validate Q5 check 5: within ~90s the pod is Running and serves
# MODE=prod (envFrom) and token file abc123 at /etc/web (secret volume)

if ! kubectl get deployment web -n q05 > /dev/null 2>&1; then
    if ! kubectl kustomize /opt/course/5 > /dev/null 2>&1; then
        echo "Error: Deployment 'web' not found in q05 - kubectl kustomize /opt/course/5 still fails, repair the kustomization first"
        exit 1
    fi
    echo "Error: Deployment 'web' not found in namespace q05 - did you run kubectl apply -k /opt/course/5?"
    exit 1
fi

PHASE=""
for i in $(seq 1 45); do
    PHASE=$(kubectl get pods -n q05 -l app=web -o jsonpath='{.items[0].status.phase}' 2>/dev/null)
    [ "$PHASE" = "Running" ] && break
    sleep 2
done

if [ "$PHASE" != "Running" ]; then
    echo "Error: no Running pod for Deployment web after 90s (phase='$PHASE')"
    exit 1
fi

MODE=$(kubectl exec deploy/web -n q05 -c web -- printenv MODE 2>/dev/null)
TOKEN=$(kubectl exec deploy/web -n q05 -c web -- cat /etc/web/token 2>/dev/null)

if [ "$MODE" = "prod" ] && [ "$TOKEN" = "abc123" ]; then
    echo "Success: pod is Running and serves MODE=prod from envFrom and token=abc123 from /etc/web"
    exit 0
fi

echo "Error: pod MODE='$MODE' (expected prod) and /etc/web/token='$TOKEN' (expected abc123)"
exit 1
