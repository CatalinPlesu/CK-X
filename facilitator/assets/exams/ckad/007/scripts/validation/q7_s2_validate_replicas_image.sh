#!/bin/bash

# Validate Q7 check 2: cluster Deployment web has 2 replicas and image nginx:1.26

if ! kubectl get deployment web -n q07 > /dev/null 2>&1; then
    if ! kubectl kustomize /opt/course/7 > /dev/null 2>&1; then
        echo "Error: Deployment web not found in q07 - kubectl kustomize /opt/course/7 still fails, repair the kustomization first"
        exit 1
    fi
    echo "Error: Deployment web not found in namespace q07 - did you run kubectl apply -k /opt/course/7?"
    exit 1
fi

REP=$(kubectl get deployment web -n q07 -o jsonpath='{.spec.replicas}' 2>/dev/null)
IMG=$(kubectl get deployment web -n q07 -o jsonpath='{.spec.template.spec.containers[?(@.name=="web")].image}' 2>/dev/null)

if [ "$REP" = "2" ] && [ "$IMG" = "nginx:1.26" ]; then
    echo "Success: Deployment web has $REP replicas and runs nginx:1.26"
    exit 0
fi

echo "Error: Deployment web replicas='$REP' (expected 2 - fix the misspelled transformer key), image='$IMG' (expected nginx:1.26)"
exit 1
