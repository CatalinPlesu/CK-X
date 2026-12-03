#!/bin/bash

# Validate Q6 check 4: cluster image is nginx:1.26 and replicas == 3

if ! kubectl get deployment prod-web -n q06 > /dev/null 2>&1; then
    if ! kubectl kustomize /opt/course/6/overlays/prod > /dev/null 2>&1; then
        echo "Error: Deployment prod-web not found in q06 - kubectl kustomize /opt/course/6/overlays/prod still fails, fix the overlay first"
        exit 1
    fi
    echo "Error: Deployment prod-web not found in namespace q06 - did you run kubectl apply -k /opt/course/6/overlays/prod?"
    exit 1
fi

IMG=$(kubectl get deployment prod-web -n q06 -o jsonpath='{.spec.template.spec.containers[?(@.name=="web")].image}' 2>/dev/null)
REP=$(kubectl get deployment prod-web -n q06 -o jsonpath='{.spec.replicas}' 2>/dev/null)

if [ "$IMG" = "nginx:1.26" ] && [ "$REP" = "3" ]; then
    echo "Success: prod-web runs nginx:1.26 with $REP replicas"
    exit 0
fi

echo "Error: prod-web image='$IMG' (expected nginx:1.26), spec.replicas='$REP' (expected 3 - the replicas transformer must target the ORIGINAL name 'web')"
exit 1
