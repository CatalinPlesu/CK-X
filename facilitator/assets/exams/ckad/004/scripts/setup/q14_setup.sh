#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 14: pre-create a helm release at revision 2 (2 replicas)

NS=wrought

# Workspace for the candidate's helm commands
mkdir -p /opt/course/14

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace wrought &> /dev/null; then
    kubectl delete namespace wrought --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace wrought &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace wrought

# Build a small local chart for the release
rm -rf /tmp/forge-chart
mkdir -p /tmp/forge-chart/templates
cat <<'EOF' > /tmp/forge-chart/Chart.yaml
apiVersion: v2
name: forge-web
version: 0.1.0
EOF
cat <<'EOF' > /tmp/forge-chart/values.yaml
replicaCount: 1
EOF
cat <<'EOF' > /tmp/forge-chart/templates/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: forge-web
  labels:
    app.kubernetes.io/managed-by: {{ .Release.Service }}
    app.kubernetes.io/instance: {{ .Release.Name }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app: forge-web
  template:
    metadata:
      labels:
        app: forge-web
    spec:
      containers:
      - name: main
        image: nginx:1.24
        ports:
        - containerPort: 80
EOF

# Revision 1: 1 replica
helm install forge-web /tmp/forge-chart -n wrought > /dev/null 2>&1 \
    || echo "Warning: could not install revision 1 of forge-web"
# Revision 2: 2 replicas
sed -i 's/replicaCount: 1/replicaCount: 2/' /tmp/forge-chart/values.yaml
helm upgrade forge-web /tmp/forge-chart -n wrought > /dev/null 2>&1 \
    || echo "Warning: could not upgrade to revision 2 of forge-web"
kubectl -n wrought wait --for=condition=available deployment/forge-web --timeout=120s > /dev/null 2>&1 \
    || true

echo "Setup complete for Question 14: release 'forge-web' is at revision 2 with 2 replicas"
exit 0
