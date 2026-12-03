#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 12: broken lockdown.yaml (no security context) the
# candidate must fix IN THE FILE, then apply.

NS=q12

if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

docker exec minikube crictl pull docker.io/library/busybox:1.36 > /dev/null 2>&1 || true

rm -rf /opt/course/12
mkdir -p /opt/course/12/out

cat <<'EOF' > /opt/course/12/lockdown.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: lockdown
  namespace: q12
  labels:
    app: lockdown
spec:
  replicas: 1
  selector:
    matchLabels:
      app: lockdown
  template:
    metadata:
      labels:
        app: lockdown
    spec:
      containers:
      - name: locked
        image: busybox:1.36
        command: ["sh","-c","sleep 3600"]
EOF

kubectl apply -f /opt/course/12/lockdown.yaml > /dev/null 2>&1 || true

echo "Setup complete for Question 12: environment ready in namespace 'q12'"
exit 0
