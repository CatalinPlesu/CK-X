#!/bin/bash

# End-to-end positive: a frontend pod must reach backend-svc on port 8080

POD=$(kubectl get pods -n netpol-ns -l role=frontend --field-selector status.phase=Running -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)

if [ -z "$POD" ]; then
    echo "Error: no Running frontend pod found in namespace netpol-ns"
    exit 1
fi

for i in 1 2 3; do
    if kubectl exec "$POD" -n netpol-ns -- wget -q -T 5 -O- http://backend-svc:8080 > /dev/null 2>&1; then
        echo "Success: frontend pod $POD reaches backend-svc:8080 through the policies"
        exit 0
    fi
    sleep 3
done

echo "Error: frontend pod $POD cannot reach backend-svc:8080 (allow policy missing or wrong?)"
exit 1
