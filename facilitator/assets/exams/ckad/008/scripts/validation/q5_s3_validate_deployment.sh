#!/bin/bash

# Validate the live prod-web deployment: replicas, image, labels, limits.

if ! kubectl get deployment prod-web -n q05 > /dev/null 2>&1; then
    echo "Error: Deployment prod-web not found in q05 - did you run kubectl apply -k?"
    exit 1
fi

REPL=$(kubectl get deployment prod-web -n q05 -o jsonpath='{.spec.replicas}' 2> /dev/null)
IMG=$(kubectl get deployment prod-web -n q05 -o jsonpath='{.spec.template.spec.containers[0].image}' 2> /dev/null)
LBL=$(kubectl get deployment prod-web -n q05 -o jsonpath='{.metadata.labels.env}' 2> /dev/null)
PLBL=$(kubectl get deployment prod-web -n q05 -o jsonpath='{.spec.template.metadata.labels.env}' 2> /dev/null)
CPU=$(kubectl get deployment prod-web -n q05 -o jsonpath='{.spec.template.spec.containers[0].resources.limits.cpu}' 2> /dev/null)
MEM=$(kubectl get deployment prod-web -n q05 -o jsonpath='{.spec.template.spec.containers[0].resources.limits.memory}' 2> /dev/null)

if [ "$REPL" != "3" ]; then echo "Error: prod-web has $REPL replicas, expected 3"; exit 1; fi
if [ "$IMG" != "nginx:1.26" ]; then echo "Error: prod-web runs '$IMG', expected nginx:1.26"; exit 1; fi
if [ "$LBL" != "prod" ] || [ "$PLBL" != "prod" ]; then echo "Error: env=prod missing (object: $LBL, pod template: $PLBL)"; exit 1; fi
if [ "$CPU" != "200m" ] || [ "$MEM" != "128Mi" ]; then echo "Error: limits not merged (cpu=$CPU mem=$MEM), expected 200m/128Mi"; exit 1; fi

echo "Success: prod-web runs 3x nginx:1.26 with env=prod and limits 200m/128Mi"
exit 0
