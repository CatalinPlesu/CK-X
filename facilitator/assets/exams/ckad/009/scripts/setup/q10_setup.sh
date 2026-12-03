#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 10: Pod mystery-pod that crashes about every 30 seconds

NS=triton

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

if ! kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: mystery-pod
  namespace: triton
  labels:
    app: mystery
spec:
  containers:
  - name: app
    image: bash:5
    imagePullPolicy: IfNotPresent
    command: ["bash", "-c"]
    args:
    - 'echo "starting app v0.7.3"; sleep 30; echo "ERROR: upstream service unreachable"; exit 1'
  restartPolicy: Always
EOF
then
    echo "ERROR: failed to create pod 'mystery-pod' in namespace '$NS'" >&2
    exit 1
fi

mkdir -p /course/10
# remove stale output from a previous run
rm -f /course/10/error.log

echo "Setup complete for Question 10: Pod 'mystery-pod' (crashlooping) ready in namespace 'triton'"
exit 0
