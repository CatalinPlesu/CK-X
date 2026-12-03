#!/bin/bash

# Validate the locked deployment runs and serves: pod ready within ~120s AND
# wget http://127.0.0.1:8080/state from inside the pod prints ok

if ! kubectl get deployment locked -n q15 > /dev/null 2>&1; then
    echo "Error: Deployment 'locked' does not exist in namespace q15"
    exit 1
fi

if ! kubectl -n q15 wait --for=condition=available deployment/locked --timeout=120s > /dev/null 2>&1; then
    kubectl -n q15 get pod -l app=locked --no-headers 2>/dev/null
    echo "Error: deployment locked never became available within 120s (still crash-looping?)"
    exit 1
fi

for i in $(seq 1 10); do
    BODY=$(kubectl -n q15 exec deploy/locked -- wget -q -O- http://127.0.0.1:8080/state 2>/dev/null) || { sleep 3; continue; }
    if printf '%s' "$BODY" | grep -q 'ok'; then
        echo "Success: locked is Running and serves /state with 'ok' on port 8080"
        exit 0
    fi
    sleep 3
done

echo "Error: the pod is Running but http://127.0.0.1:8080/state did not return 'ok' (is the container serving on 8080?)"
exit 1
