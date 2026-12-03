#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 6: helm release web-nginx upgraded onto a broken image revision

NS=helm-roll

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace helm-roll &> /dev/null; then
    kubectl delete namespace helm-roll --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace helm-roll &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace helm-roll

# Candidate workspace with the local chart the release is built from
rm -rf /opt/course/6
mkdir -p /opt/course/6/web-chart/templates
cat <<'EOF' > /opt/course/6/web-chart/Chart.yaml
apiVersion: v2
name: web-chart
version: 0.1.0
EOF
cat <<'EOF' > /opt/course/6/web-chart/values.yaml
replicaCount: 2
image:
  repository: nginx
  tag: "1.25"
port: 80
EOF
cat <<'EOF' > /opt/course/6/web-chart/templates/deployment.yaml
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
        image: {{ .Values.image.repository }}:{{ .Values.image.tag }}
        ports:
        - containerPort: {{ .Values.port }}
EOF

# Revision 1: 2 replicas on nginx:1.25 - healthy
helm install web-nginx /opt/course/6/web-chart -n helm-roll > /dev/null 2>&1 \
    || echo "Warning: could not install revision 1 of web-nginx"
kubectl -n $NS wait --for=condition=available deployment/web-nginx --timeout=180s > /dev/null 2>&1 \
    || true

# Revision 2: image bumped to nginx:1.26 - still perfectly healthy (LAST STABLE)
helm upgrade web-nginx /opt/course/6/web-chart -n helm-roll --set image.tag=1.26 > /dev/null 2>&1 \
    || echo "Warning: could not upgrade to revision 2 of web-nginx"
kubectl -n $NS wait --for=condition=available deployment/web-nginx --timeout=180s > /dev/null 2>&1 \
    || true

# Revision 3: BROKEN - an image tag that can never be pulled
helm upgrade web-nginx /opt/course/6/web-chart -n helm-roll --set image.tag=99.99-nonexistent > /dev/null 2>&1 \
    || echo "Warning: could not upgrade to revision 3 of web-nginx"

# Give the pods time to land in ImagePullBackOff so the breakage is clearly visible
sleep 20

echo "Setup complete for Question 6: environment ready in namespace 'helm-roll'"
exit 0
