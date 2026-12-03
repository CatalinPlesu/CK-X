#!/bin/bash

# Validate Q7 check 3: label team=blue on Deployment web AND Service web

if ! kubectl get deployment web -n q07 > /dev/null 2>&1; then
    if ! kubectl kustomize /opt/course/7 > /dev/null 2>&1; then
        echo "Error: Deployment web not found in q07 - kubectl kustomize /opt/course/7 still fails, repair the kustomization first"
        exit 1
    fi
    echo "Error: Deployment web not found in namespace q07 - did you run kubectl apply -k /opt/course/7?"
    exit 1
fi

if ! kubectl get service web -n q07 > /dev/null 2>&1; then
    echo "Error: Service web not found in namespace q07 - the Service must be applied too"
    exit 1
fi

DEPLOY_TEAM=$(kubectl get deployment web -n q07 -o jsonpath='{.metadata.labels.team}' 2>/dev/null)
SERVICE_TEAM=$(kubectl get service web -n q07 -o jsonpath='{.metadata.labels.team}' 2>/dev/null)

if [ "$DEPLOY_TEAM" = "blue" ] && [ "$SERVICE_TEAM" = "blue" ]; then
    echo "Success: Deployment web and Service web both carry team=blue"
    exit 0
fi

echo "Error: team label is deployment='$DEPLOY_TEAM', service='$SERVICE_TEAM' (both expected blue)"
exit 1
