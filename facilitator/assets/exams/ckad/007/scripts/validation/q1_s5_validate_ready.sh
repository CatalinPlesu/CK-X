#!/bin/bash

# Validate Service blog-webchart serves on port 8080 and 2 pods are Ready

if ! kubectl get service blog-webchart -n q01 > /dev/null 2>&1; then
    echo "Error: service blog-webchart not found in q01 - was release blog installed?"
    exit 1
fi

OK=0
PORT=""; READY="0"
for i in $(seq 1 10); do
    PORT=$(kubectl get service blog-webchart -n q01 -o jsonpath='{.spec.ports[0].port}' 2>/dev/null)
    READY=$(kubectl get deployment blog-webchart -n q01 -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
    READY=${READY:-0}
    if [ "$PORT" = "8080" ] && [ "$READY" = "2" ]; then
        OK=1
        break
    fi
    sleep 3
done

if [ "$OK" -eq 1 ]; then
    echo "Success: service blog-webchart serves on port 8080 and 2 pods are Ready"
    exit 0
fi
echo "Error: expected service port 8080 with 2 ready pods (port: $PORT, readyReplicas: $READY)"
exit 1
