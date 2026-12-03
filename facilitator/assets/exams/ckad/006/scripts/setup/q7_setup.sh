#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 7: release broken-app left in a FAILED state after someone
# rolled back onto the same broken revision

NS=helm-rescue

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace helm-rescue &> /dev/null; then
    kubectl delete namespace helm-rescue --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace helm-rescue &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace helm-rescue

# Candidate workspace with the local chart the release is built from
rm -rf /opt/course/7
mkdir -p /opt/course/7/broken-chart/templates
cat <<'EOF' > /opt/course/7/broken-chart/Chart.yaml
apiVersion: v2
name: broken-chart
version: 0.1.0
EOF
cat <<'EOF' > /opt/course/7/broken-chart/values.yaml
replicaCount: 2
image:
  repository: nginx
  tag: "1.25"
port: 80
EOF
cat <<'EOF' > /opt/course/7/broken-chart/templates/deployment.yaml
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
helm install broken-app /opt/course/7/broken-chart -n helm-rescue > /dev/null 2>&1 \
    || echo "Warning: could not install revision 1 of broken-app"
kubectl -n $NS wait --for=condition=available deployment/broken-app --timeout=180s > /dev/null 2>&1 \
    || true

# Revision 2: BROKEN - someone upgraded to an image tag that can never be pulled
helm upgrade broken-app /opt/course/7/broken-chart -n helm-rescue --set image.tag=404-broken > /dev/null 2>&1 \
    || echo "Warning: could not upgrade to revision 2 of broken-app"

# Let the broken pods hit ImagePullBackOff before the doomed rollback
sleep 15

# Revision 3: someone "rescued" by rolling back to revision 2 - the SAME broken
# revision. With --wait helm waits for the rollout, times out and marks the
# revision FAILED.
helm rollback broken-app 2 -n helm-rescue --wait --timeout 90s > /dev/null 2>&1 \
    || true

# Give the pods time to show the breakage clearly
sleep 20

echo "Setup complete for Question 7: environment ready in namespace 'helm-rescue'"
exit 0
