#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 15: Deployment 'locked' crashloops for two stacked reasons
# (read-only /tmp AND privileged port 80 as non-root) while carrying a strict
# securityContext the candidate must keep intact.

NS=q15

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace q15 &> /dev/null; then
    kubectl delete namespace q15 --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace q15 &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace q15

# Candidate workspace
mkdir -p /opt/course/15

# The broken, hardened deployment
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: apps/v1
kind: Deployment
metadata:
  name: locked
  namespace: q15
spec:
  replicas: 1
  selector:
    matchLabels:
      app: locked
  template:
    metadata:
      labels:
        app: locked
    spec:
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "echo ok > /tmp/state && httpd -f -p 80 -h /tmp"]
        securityContext:
          runAsUser: 1000
          runAsNonRoot: true
          readOnlyRootFilesystem: true
EOF

# Give the pod time to land in its crash so the breakage is clearly visible
for i in $(seq 1 20); do
    kubectl -n q15 get pod -l app=locked --no-headers 2>/dev/null | grep -qE 'Error|CrashLoopBackOff' && break
    sleep 3
done
kubectl -n q15 get pod -l app=locked --no-headers 2>/dev/null | grep -qE 'Error|CrashLoopBackOff' \
    || echo "Warning: the locked pod is not crash-looping as expected"

echo "Setup complete for Question 15: environment ready in namespace 'q15'"
exit 0
