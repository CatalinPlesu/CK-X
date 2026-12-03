#!/bin/bash

# Validate 2 pods ready on localhost:5000/q13/web:v1 (the post-rollback state)

if ! kubectl get deployment web-webchart -n q13 > /dev/null 2>&1; then
    echo "Error: Deployment 'web-webchart' does not exist in namespace q13 (was 'helm install web exam/webchart' run?)"
    exit 1
fi

IMAGE=$(kubectl get deployment web-webchart -n q13 -o jsonpath='{.spec.template.spec.containers[*].image}' 2>/dev/null)
if ! printf '%s' "$IMAGE" | grep -qw 'localhost:5000/q13/web:v1'; then
    echo "Error: web-webchart runs image '$IMAGE'; expected localhost:5000/q13/web:v1 after the rollback"
    exit 1
fi

READY=""
for i in $(seq 1 10); do
    READY=$(kubectl get deployment web-webchart -n q13 -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
    [ "$READY" = "2" ] && break
    sleep 3
done

if [ "$READY" = "2" ]; then
    echo "Success: 2 pods ready on localhost:5000/q13/web:v1"
    exit 0
else
    echo "Error: web-webchart has '$READY' ready replicas; expected 2"
    exit 1
fi
