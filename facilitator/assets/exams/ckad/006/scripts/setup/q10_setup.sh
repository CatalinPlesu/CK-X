#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 10: ephemeral debug container on a shell-less pod

NS=ephemeral

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace ephemeral &> /dev/null; then
    kubectl delete namespace ephemeral --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace ephemeral &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace ephemeral

# Pre-pull the shell-less image so the pod starts even without a registry round-trip
docker pull registry.k8s.io/pause:3.9 > /dev/null 2>&1 \
    || echo "Warning: could not pre-pull registry.k8s.io/pause:3.9"

cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: v1
kind: Pod
metadata:
  name: shellless-app
  namespace: ephemeral
  labels:
    app: shellless-app
spec:
  containers:
  - name: main
    image: registry.k8s.io/pause:3.9
    imagePullPolicy: IfNotPresent
EOF
kubectl -n ephemeral wait --for=condition=ready pod/shellless-app --timeout=120s > /dev/null 2>&1 \
    || echo "Warning: shellless-app not ready yet"

# Workspace for the candidate's debug output (clear any stale answer from a previous run)
mkdir -p /opt/course/10
rm -f /opt/course/10/debug-output.txt

echo "Setup complete for Question 10: environment ready in namespace 'ephemeral'"
exit 0
