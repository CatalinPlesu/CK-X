#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 2: pod that crash loops because its entrypoint refuses to run as root

NS=secfix

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace secfix &> /dev/null; then
    kubectl delete namespace secfix --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace secfix &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace secfix

# Candidate workspace (clear any stale answer from a previous run)
mkdir -p /opt/course/2
rm -f /opt/course/2/pod.yaml

# The pod starts as root (no securityContext), so `id -u` is 0, the [ ] test
# fails, the sh -c chain exits 1 and the container restarts forever.
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: v1
kind: Pod
metadata:
  name: secure-worker
  namespace: secfix
  labels:
    app: secure-worker
spec:
  containers:
  - name: worker
    image: busybox:1.36
    command: ["sh","-c","[ \"$(id -u)\" -ne 0 ] && echo locked-in && sleep infinity"]
EOF

# Give the container time to crash at least once so the loop is visible
sleep 20

echo "Setup complete for Question 2: environment ready in namespace 'secfix'"
exit 0
