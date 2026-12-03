#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 2: namespace neptune with ServiceAccount neptune-sa-v2

NS=neptune

# This script owns namespace neptune (lexicographically the first neptune
# setup), so recreate it to guarantee a clean, deterministic state
if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

# ServiceAccount the deployment has to run under
kubectl apply -f - <<EOF
apiVersion: v1
kind: ServiceAccount
metadata:
  name: neptune-sa-v2
  namespace: $NS
EOF

echo "Setup complete for Question 2: namespace 'neptune' with ServiceAccount 'neptune-sa-v2' ready"
exit 0
