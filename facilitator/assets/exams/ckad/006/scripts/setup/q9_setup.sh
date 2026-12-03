#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 9: StatefulSet + headless service + SRV record capture

NS=headless

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace headless &> /dev/null; then
    kubectl delete namespace headless --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace headless &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace headless

# Workspace for the candidate's SRV output (clear any stale answer from a previous run)
mkdir -p /opt/course/9
rm -f /opt/course/9/srv.txt

echo "Setup complete for Question 9: environment ready in namespace 'headless'"
exit 0
