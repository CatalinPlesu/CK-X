#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 8: kustomize base for a production overlay

NS=grain

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace grain &> /dev/null; then
    kubectl delete namespace grain --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace grain &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace grain


# Kustomize base the candidate will overlay
mkdir -p /opt/course/8/base
cat <<'EOF' > /opt/course/8/base/kustomization.yaml
resources:
- deployment.yaml
EOF
cat <<'EOF' > /opt/course/8/base/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: my-app
spec:
  replicas: 1
  selector:
    matchLabels:
      app: my-app
  template:
    metadata:
      labels:
        app: my-app
    spec:
      containers:
      - name: app
        image: nginx:1.24
        ports:
        - containerPort: 80
EOF

echo "Setup complete for Question 8: base ready at /opt/course/8/base"
exit 0
