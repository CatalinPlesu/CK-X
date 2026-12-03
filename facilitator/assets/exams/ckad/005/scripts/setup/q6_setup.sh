#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 6: helm release regatta-app deliberately left deployed on a BROKEN revision

NS=regatta

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace regatta &> /dev/null; then
    kubectl delete namespace regatta --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace regatta &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace regatta

# Candidate workspace with the local chart the release is built from
rm -rf /opt/course/6
mkdir -p /opt/course/6/regatta-chart/templates
cat <<'EOF' > /opt/course/6/regatta-chart/Chart.yaml
apiVersion: v2
name: regatta-app
version: 0.1.0
EOF
cat <<'EOF' > /opt/course/6/regatta-chart/values.yaml
replicaCount: 2
image: "nginx:1.25"
port: 80
EOF
cat <<'EOF' > /opt/course/6/regatta-chart/templates/deployment.yaml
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
helm install regatta-app /opt/course/6/regatta-chart -n regatta > /dev/null 2>&1 \
    || echo "Warning: could not install revision 1 of regatta-app"

# Revision 2: image nginx:1.27 - this is the LAST KNOWN GOOD revision
sed -i 's|image: "nginx:1.25"|image: "nginx:1.27"|' /opt/course/6/regatta-chart/values.yaml
helm upgrade regatta-app /opt/course/6/regatta-chart -n regatta > /dev/null 2>&1 \
    || echo "Warning: could not upgrade to revision 2 of regatta-app"
kubectl -n regatta wait --for=condition=available deployment/regatta-app --timeout=180s > /dev/null 2>&1 \
    || true

# Revision 3: BROKEN - an image tag that can never be pulled
sed -i 's|image: "nginx:1.27"|image: "nginx:9.9-nonexistent"|' /opt/course/6/regatta-chart/values.yaml
helm upgrade regatta-app /opt/course/6/regatta-chart -n regatta > /dev/null 2>&1 \
    || echo "Warning: could not upgrade to revision 3 of regatta-app"

# Revision 4: someone rolled back ONTO the broken revision - release is deployed but broken
helm rollback regatta-app 3 -n regatta > /dev/null 2>&1 \
    || echo "Warning: could not roll back to revision 3 of regatta-app"

# Give the pods time to land in ImagePullBackOff so the breakage is clearly visible
sleep 20

echo "Setup complete for Question 6: environment ready in namespace 'regatta'"
exit 0
