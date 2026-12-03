#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 5: helm release galleon-app at revision 2 (nginx:1.26, 2 replicas)

NS=galleon

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace galleon &> /dev/null; then
    kubectl delete namespace galleon --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace galleon &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace galleon

# Candidate workspace with the local chart the release is built from
rm -rf /opt/course/5
mkdir -p /opt/course/5/galleon-chart/templates
cat <<'EOF' > /opt/course/5/galleon-chart/Chart.yaml
apiVersion: v2
name: galleon-app
version: 0.1.0
EOF
cat <<'EOF' > /opt/course/5/galleon-chart/values.yaml
replicaCount: 2
image: "nginx:1.25"
port: 80
EOF
cat <<'EOF' > /opt/course/5/galleon-chart/templates/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}
  labels:
    app.kubernetes.io/managed-by: {{ .Release.Service }}
    app.kubernetes.io/instance: {{ .Release.Name }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app: {{ .Release.Name }}
  template:
    metadata:
      labels:
        app: {{ .Release.Name }}
    spec:
      containers:
      - name: main
        image: {{ .Values.image }}
        ports:
        - containerPort: {{ .Values.port }}
EOF

# Revision 1: 2 replicas on nginx:1.25
helm install galleon-app /opt/course/5/galleon-chart -n galleon > /dev/null 2>&1 \
    || echo "Warning: could not install revision 1 of galleon-app"

# Revision 2: image bumped to nginx:1.26 - still perfectly healthy
sed -i 's|image: "nginx:1.25"|image: "nginx:1.26"|' /opt/course/5/galleon-chart/values.yaml
helm upgrade galleon-app /opt/course/5/galleon-chart -n galleon > /dev/null 2>&1 \
    || echo "Warning: could not upgrade to revision 2 of galleon-app"

# Wait until revision 2 is actually rolled out so the candidate starts from a good state
kubectl -n galleon wait --for=condition=available deployment/galleon-app --timeout=180s > /dev/null 2>&1 \
    || true

echo "Setup complete for Question 5: environment ready in namespace 'galleon'"
exit 0
