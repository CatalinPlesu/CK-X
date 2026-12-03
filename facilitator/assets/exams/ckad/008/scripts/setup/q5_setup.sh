#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 5: kustomize base + empty prod overlay (JSON6902 drill).
# The base must remain untouched - baseline hashes are stored outside the
# candidate tree in /root/.ckx-baselines.

NS=q05

if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

docker exec minikube crictl pull docker.io/library/nginx:1.25 > /dev/null 2>&1 || true
docker exec minikube crictl pull docker.io/library/nginx:1.26 > /dev/null 2>&1 || true

rm -rf /opt/course/5
mkdir -p /opt/course/5/base /opt/course/5/overlays/prod

cat <<'EOF' > /opt/course/5/base/deployment.yaml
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

cat <<'EOF' > /opt/course/5/base/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
EOF

cat <<'EOF' > /opt/course/5/base/kustomization.yaml
resources:
- deployment.yaml
- service.yaml
EOF

# Baseline hashes live outside the candidate workspace
mkdir -p /root/.ckx-baselines
sha256sum /opt/course/5/base/deployment.yaml /opt/course/5/base/service.yaml /opt/course/5/base/kustomization.yaml > /root/.ckx-baselines/q5-base.sha256

echo "Setup complete for Question 5: environment ready in namespace 'q05'"
exit 0
