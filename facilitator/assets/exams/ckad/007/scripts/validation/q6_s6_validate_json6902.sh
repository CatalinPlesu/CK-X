#!/bin/bash

# Validate Q6 check 6: Service prod-web has port 8080 (JSON6902) and targetPort 80

if ! kubectl get service prod-web -n q06 > /dev/null 2>&1; then
    if ! kubectl kustomize /opt/course/6/overlays/prod > /dev/null 2>&1; then
        echo "Error: Service prod-web not found in q06 - kubectl kustomize /opt/course/6/overlays/prod still fails, fix the overlay first"
        exit 1
    fi
    echo "Error: Service prod-web not found in namespace q06 - did you run kubectl apply -k /opt/course/6/overlays/prod?"
    exit 1
fi

PORT=$(kubectl get service prod-web -n q06 -o jsonpath='{.spec.ports[0].port}' 2>/dev/null)
TARGET=$(kubectl get service prod-web -n q06 -o jsonpath='{.spec.ports[0].targetPort}' 2>/dev/null)

if [ "$PORT" = "8080" ] && [ "$TARGET" = "80" ]; then
    echo "Success: Service prod-web exposes port 8080 to targetPort 80"
    exit 0
fi

echo "Error: Service prod-web port='$PORT' targetPort='$TARGET' (expected 8080/80 - the JSON6902 patch must change only spec.ports[0].port)"
exit 1
