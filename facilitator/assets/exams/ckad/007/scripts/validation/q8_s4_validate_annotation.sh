#!/bin/bash

# Validate Q8 check 4: Deployment AND Service carry the owner=platform annotation

if ! kubectl kustomize /opt/course/8 > /dev/null 2>&1; then
    echo "Error: kubectl kustomize /opt/course/8 fails - the kustomization or base/all.yaml is broken, fix the render before the cluster checks"
    exit 1
fi

if ! kubectl get deployment legacy-webchart -n q08 > /dev/null 2>&1; then
    echo "Error: Deployment legacy-webchart not found in namespace q08 - did you run kubectl apply -k /opt/course/8?"
    exit 1
fi

if ! kubectl get service legacy-webchart -n q08 > /dev/null 2>&1; then
    echo "Error: Service legacy-webchart not found in namespace q08 - the Service must be applied too"
    exit 1
fi

DEPLOY_ANN=$(kubectl get deployment legacy-webchart -n q08 -o jsonpath='{.metadata.annotations.owner}' 2>/dev/null)
SERVICE_ANN=$(kubectl get service legacy-webchart -n q08 -o jsonpath='{.metadata.annotations.owner}' 2>/dev/null)

if [ "$DEPLOY_ANN" = "platform" ] && [ "$SERVICE_ANN" = "platform" ]; then
    echo "Success: Deployment legacy-webchart and Service legacy-webchart both carry owner=platform"
    exit 0
fi

echo "Error: owner annotation is deployment='$DEPLOY_ANN', service='$SERVICE_ANN' (both expected platform - use commonAnnotations)"
exit 1
