#!/bin/bash

# Validate the Ingress exists with v1 apiVersion and class nginx.

if ! kubectl get ingress edge -n q16 > /dev/null 2>&1; then
    echo "Error: Ingress edge does not exist in namespace q16"
    exit 1
fi

APIV=$(kubectl get ingress edge -n q16 -o jsonpath='{.apiVersion}' 2> /dev/null)
CLASS=$(kubectl get ingress edge -n q16 -o jsonpath='{.spec.ingressClassName}' 2> /dev/null)

if [ "$APIV" != "networking.k8s.io/v1" ]; then
    echo "Error: Ingress apiVersion is '$APIV', expected networking.k8s.io/v1"
    exit 1
fi
if [ "$CLASS" != "nginx" ]; then
    echo "Error: Ingress ingressClassName is '$CLASS', expected nginx"
    exit 1
fi

echo "Success: Ingress edge is v1 with ingressClassName nginx"
exit 0
