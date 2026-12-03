#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 6: overlay with both strategic-merge and JSON6902 patches

NS=q06

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace q06 &> /dev/null; then
    kubectl delete namespace q06 --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace q06 &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace q06

# Kustomize base + an EMPTY prod overlay for the candidate to build
rm -rf /opt/course/6
mkdir -p /opt/course/6/base /opt/course/6/overlays/prod
cat <<'EOF' > /opt/course/6/base/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  labels:
    app: web
spec:
  replicas: 1
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
      - name: web
        image: nginx:1.25
        ports:
        - containerPort: 80
EOF
cat <<'EOF' > /opt/course/6/base/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: web
  labels:
    app: web
spec:
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
EOF
cat <<'EOF' > /opt/course/6/base/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - deployment.yaml
  - service.yaml
EOF

# Baseline hashes so validation can detect edits to ANY base file
sha256sum /opt/course/6/base/kustomization.yaml /opt/course/6/base/deployment.yaml /opt/course/6/base/service.yaml > /opt/course/6/.baseline-hashes

# Best-effort pre-pull so the graded pods start quickly (overlay bumps to 1.26)
if command -v minikube > /dev/null 2>&1 && command -v timeout > /dev/null 2>&1; then
    timeout 60 minikube image pull nginx:1.25 > /dev/null 2>&1 || true
    timeout 60 minikube image pull nginx:1.26 > /dev/null 2>&1 || true
fi

echo "Setup complete for Question 6: environment ready in namespace 'q06'"
exit 0
