#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 3: kustomize overlay (image/replica/label)

NS=keel

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace keel &> /dev/null; then
    kubectl delete namespace keel --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace keel &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace keel

# Kustomize base + an unfinished prod overlay for the candidate to complete
mkdir -p /opt/course/3/base /opt/course/3/overlays/prod
cat <<'EOF' > /opt/course/3/base/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: keel-app
  labels:
    app: keel
spec:
  replicas: 1
  selector:
    matchLabels:
      app: keel
  template:
    metadata:
      labels:
        app: keel
    spec:
      containers:
      - name: main
        image: nginx:1.25
        ports:
        - containerPort: 80
EOF
cat <<'EOF' > /opt/course/3/base/kustomization.yaml
resources:
  - deployment.yaml
EOF
cat <<'EOF' > /opt/course/3/overlays/prod/kustomization.yaml
resources:
  - ../base
# TODO: make the prod overlay
#   - deploy into the namespace: keel
#   - update the image to nginx:1.27
#   - scale to 3 replicas
#   - add the label tier=web to every resource
EOF

echo "Setup complete for Question 3: environment ready in namespace 'keel'"
exit 0
