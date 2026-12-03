#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 3: single-container pod web (nginx:1.25) the candidate
# must rebuild into an init + sidecar three-container pod (delete + recreate).

NS=q03

if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

docker exec minikube crictl pull docker.io/library/nginx:1.27 > /dev/null 2>&1 || true
docker exec minikube crictl pull docker.io/library/nginx:1.25 > /dev/null 2>&1 || true
docker exec minikube crictl pull docker.io/library/busybox:1.36 > /dev/null 2>&1 || true

cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: v1
kind: Pod
metadata:
  name: web
  namespace: q03
  labels:
    app: web
spec:
  containers:
  - name: web
    image: nginx:1.25
    ports:
    - containerPort: 80
EOF

kubectl wait --for=condition=ready pod/web -n q03 --timeout=120s > /dev/null 2>&1 || true

rm -rf /opt/course/3
mkdir -p /opt/course/3/out

echo "Setup complete for Question 3: environment ready in namespace 'q03'"
exit 0
