#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 17: Deployment template without init container.
# The template is only written to disk, the candidate applies it.

NS=mars

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

mkdir -p /course/17
cat <<'EOF' > /course/17/test-init-container.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: test-init-container
  namespace: mars
spec:
  replicas: 1
  selector:
    matchLabels:
      id: test-init-container
  template:
    metadata:
      labels:
        id: test-init-container
    spec:
      volumes:
      - name: web-content
        emptyDir: {}
      containers:
      - image: nginx:1-alpine
        name: nginx
        volumeMounts:
        - name: web-content
          mountPath: /usr/share/nginx/html
        ports:
        - containerPort: 80
EOF

echo "Setup complete for Question 17: /course/17/test-init-container.yaml ready"
exit 0
