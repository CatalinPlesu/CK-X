#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 13: projected volume with token audience + configmap

NS=billet

# Workspace for the candidate's pod manifest
mkdir -p /opt/course/13

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace billet &> /dev/null; then
    kubectl delete namespace billet --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace billet &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace billet

cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: v1
kind: ConfigMap
metadata:
  name: billet-cfg
  namespace: billet
data:
  cfg.txt: "projected mount ok"
EOF

echo "Setup complete for Question 13: configmap billet-cfg ready in 'billet'"
exit 0
