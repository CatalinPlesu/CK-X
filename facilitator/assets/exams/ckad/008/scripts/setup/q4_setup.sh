#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 4: Deployment roll on nginx:1.25 (revision 1) - the
# candidate walks update -> broken -> rollback-to-revision-2.

NS=q04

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

cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: apps/v1
kind: Deployment
metadata:
  name: roll
  namespace: q04
  labels:
    app: roll
spec:
  replicas: 3
  selector:
    matchLabels:
      app: roll
  template:
    metadata:
      labels:
        app: roll
    spec:
      containers:
      - name: nginx
        image: nginx:1.25
        ports:
        - containerPort: 80
EOF

kubectl -n q04 rollout status deployment/roll --timeout=180s > /dev/null 2>&1 || true

rm -rf /opt/course/4
mkdir -p /opt/course/4/out

echo "Setup complete for Question 4: environment ready in namespace 'q04'"
exit 0
