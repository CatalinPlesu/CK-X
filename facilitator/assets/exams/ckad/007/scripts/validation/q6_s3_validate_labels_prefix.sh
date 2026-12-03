#!/bin/bash

# Validate Q6 check 3: cluster objects prod-web exist and carry env=prod

if ! kubectl get deployment prod-web -n q06 > /dev/null 2>&1; then
    if ! kubectl kustomize /opt/course/6/overlays/prod > /dev/null 2>&1; then
        echo "Error: Deployment prod-web not found in q06 - kubectl kustomize /opt/course/6/overlays/prod still fails, fix the overlay first"
        exit 1
    fi
    echo "Error: Deployment prod-web not found in namespace q06 - did you run kubectl apply -k /opt/course/6/overlays/prod?"
    exit 1
fi

if ! kubectl get service prod-web -n q06 > /dev/null 2>&1; then
    echo "Error: Service prod-web not found in namespace q06 - the Service must be applied too"
    exit 1
fi

DEPLOY_ENV=$(kubectl get deployment prod-web -n q06 -o jsonpath='{.metadata.labels.env}' 2>/dev/null)
TEMPLATE_ENV=$(kubectl get deployment prod-web -n q06 -o jsonpath='{.spec.template.metadata.labels.env}' 2>/dev/null)
SERVICE_ENV=$(kubectl get service prod-web -n q06 -o jsonpath='{.metadata.labels.env}' 2>/dev/null)

if [ "$DEPLOY_ENV" = "prod" ] && [ "$TEMPLATE_ENV" = "prod" ] && [ "$SERVICE_ENV" = "prod" ]; then
    echo "Success: Deployment prod-web (metadata + pod template) and Service prod-web all carry env=prod"
    exit 0
fi

echo "Error: env label is deployment.metadata='$DEPLOY_ENV', pod-template='$TEMPLATE_ENV', service.metadata='$SERVICE_ENV' (all expected prod - use commonLabels or labels with includeTemplates: true)"
exit 1
