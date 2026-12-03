#!/bin/bash

# Validate Q6 check 5: the strategic-merge patch ADDED limits to container web
# while keeping its image and ports (merged, not replaced)

if ! kubectl get deployment prod-web -n q06 > /dev/null 2>&1; then
    if ! kubectl kustomize /opt/course/6/overlays/prod > /dev/null 2>&1; then
        echo "Error: Deployment prod-web not found in q06 - kubectl kustomize /opt/course/6/overlays/prod still fails, fix the overlay first"
        exit 1
    fi
    echo "Error: Deployment prod-web not found in namespace q06 - did you run kubectl apply -k /opt/course/6/overlays/prod?"
    exit 1
fi

CPU=$(kubectl get deployment prod-web -n q06 -o jsonpath='{.spec.template.spec.containers[?(@.name=="web")].resources.limits.cpu}' 2>/dev/null)
MEM=$(kubectl get deployment prod-web -n q06 -o jsonpath='{.spec.template.spec.containers[?(@.name=="web")].resources.limits.memory}' 2>/dev/null)
IMG=$(kubectl get deployment prod-web -n q06 -o jsonpath='{.spec.template.spec.containers[?(@.name=="web")].image}' 2>/dev/null)
PORT=$(kubectl get deployment prod-web -n q06 -o jsonpath='{.spec.template.spec.containers[?(@.name=="web")].ports[0].containerPort}' 2>/dev/null)

if [ "$CPU" = "200m" ] && [ "$MEM" = "128Mi" ] && [ "$IMG" = "nginx:1.26" ] && [ "$PORT" = "80" ]; then
    echo "Success: container web has limits cpu=200m memory=128Mi and kept its image nginx:1.26 and containerPort 80"
    exit 0
fi

echo "Error: limits.cpu='$CPU' limits.memory='$MEM' image='$IMG' containerPort='$PORT' (expected 200m/128Mi/nginx:1.26/80)"
exit 1
