#!/bin/bash

# Validate ConfigMap notes-notes carries greeting howdy and the deployment has 2 ready replicas

OK=0
GREETING=""; READY="0"
for i in $(seq 1 10); do
    GREETING=$(kubectl get configmap notes-notes -n q04 -o jsonpath='{.data.greeting}' 2>/dev/null)
    READY=$(kubectl get deployment notes -n q04 -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
    READY=${READY:-0}
    if [ "$GREETING" = "howdy" ] && [ "$READY" = "2" ]; then
        OK=1
        break
    fi
    sleep 3
done

if [ "$OK" -eq 1 ]; then
    echo "Success: configmap notes-notes carries greeting howdy and deployment notes has 2 ready replicas"
    exit 0
fi
echo "Error: expected configmap greeting howdy and 2 ready replicas (greeting: '$GREETING', readyReplicas: $READY)"
exit 1
