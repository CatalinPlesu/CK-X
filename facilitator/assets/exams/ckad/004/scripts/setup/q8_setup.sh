#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 8: kustomize overlay with images, replicas, labels

NS=ember

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace ember &> /dev/null; then
    kubectl delete namespace ember --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace ember &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace ember

mkdir -p /opt/course/8/base /opt/course/8/prod
cat <<'EOF' > /opt/course/8/base/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ember-app
  labels:
    app: ember-app
spec:
  replicas: 2
  selector:
    matchLabels:
      app: ember-app
  template:
    metadata:
      labels:
        app: ember-app
    spec:
      containers:
      - name: main
        image: nginx:1.24
        ports:
        - containerPort: 80
EOF
cat <<'EOF' > /opt/course/8/base/kustomization.yaml
resources:
  - deployment.yaml
EOF
cat <<'EOF' > /opt/course/8/prod/kustomization.yaml
resources:
  - ../base
# TODO: make the prod overlay
#   - deploy into the namespace: ember
#   - update the image tag to nginx:1.27
#   - scale to 4 replicas
#   - add the label tier=web to every resource
EOF

echo "Setup complete for Question 8: base + empty prod overlay in /opt/course/8"
exit 0
