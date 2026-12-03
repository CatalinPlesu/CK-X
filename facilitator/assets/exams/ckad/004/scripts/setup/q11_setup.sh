#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 11: organize scattered manifests with kustomize

NS=crucible

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace crucible &> /dev/null; then
    kubectl delete namespace crucible --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace crucible &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace crucible

mkdir -p /opt/course/11
cat <<'EOF' > /opt/course/11/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: crucible-app
  labels:
    component: api
spec:
  replicas: 2
  selector:
    matchLabels:
      component: api
  template:
    metadata:
      labels:
        component: api
    spec:
      containers:
      - name: main
        image: nginx:1.24
        ports:
        - containerPort: 80
EOF
cat <<'EOF' > /opt/course/11/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: crucible-svc
spec:
  selector:
    app: crucible-app
  ports:
  - port: 80
    targetPort: 80
EOF
cat <<'EOF' > /opt/course/11/configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: crucible-config
data:
  entrypoint: forge-check
EOF

echo "Setup complete for Question 11: unorganized manifests in /opt/course/11"
exit 0
