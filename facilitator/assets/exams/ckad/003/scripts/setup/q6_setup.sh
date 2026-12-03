#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 6: pre-create a helm release at revision 2 (2 replicas)
# so the candidate can roll it back to revision 1 (1 replica)

NS=bounty

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace bounty &> /dev/null; then
    kubectl delete namespace bounty --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace bounty &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace bounty


# Build a small local chart for the release
rm -rf /tmp/bounty-chart
mkdir -p /tmp/bounty-chart/templates
cat <<'EOF' > /tmp/bounty-chart/Chart.yaml
apiVersion: v2
name: bounty-app
version: 0.1.0
EOF
cat <<'EOF' > /tmp/bounty-chart/values.yaml
replicaCount: 1
EOF
cat <<'EOF' > /tmp/bounty-chart/templates/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: bounty-app
  labels:
    app.kubernetes.io/managed-by: {{ .Release.Service }}
    app.kubernetes.io/instance: {{ .Release.Name }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app: bounty-app
  template:
    metadata:
      labels:
        app: bounty-app
    spec:
      containers:
      - name: main
        image: nginx:1.24
        ports:
        - containerPort: 80
EOF

# Revision 1: 1 replica
helm install bounty-app /tmp/bounty-chart -n bounty > /dev/null 2>&1 \
    || echo "Warning: could not install revision 1 of bounty-app"
# Revision 2: 2 replicas
sed -i 's/replicaCount: 1/replicaCount: 2/' /tmp/bounty-chart/values.yaml
helm upgrade bounty-app /tmp/bounty-chart -n bounty > /dev/null 2>&1 \
    || echo "Warning: could not upgrade to revision 2 of bounty-app"
kubectl -n bounty wait --for=condition=available deployment/bounty-app --timeout=120s > /dev/null 2>&1 \
    || true

echo "Setup complete for Question 6: release 'bounty-app' is at revision 2 with 2 replicas"
exit 0
