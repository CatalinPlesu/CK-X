#!/bin/bash

# End-to-end negative: the intruder pod must NOT reach backend-svc on port 8080

POD=$(kubectl get pods -n netpol-ns -l role=nobody --field-selector status.phase=Running -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)

if [ -z "$POD" ]; then
    echo "Error: no Running intruder pod found in namespace netpol-ns"
    exit 1
fi

for i in 1 2 3; do
    if kubectl exec "$POD" -n netpol-ns -- wget -q -T 5 -O- http://backend-svc:8080 > /dev/null 2>&1; then
        echo "Error: intruder pod $POD CAN reach backend-svc:8080 (default-deny missing or too permissive?)"
        exit 1
    fi
    sleep 3
done

echo "Success: intruder pod $POD is blocked from backend-svc:8080"
exit 0
