#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 5: kustomize configMapGenerator + secretGenerator

NS=temper

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace temper &> /dev/null; then
    kubectl delete namespace temper --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace temper &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace temper

mkdir -p /opt/course/5
cat <<'EOF' > /opt/course/5/app.properties
mode=pro
EOF

echo "Setup complete for Question 5: workspace ready in /opt/course/5, namespace 'temper'"
exit 0
