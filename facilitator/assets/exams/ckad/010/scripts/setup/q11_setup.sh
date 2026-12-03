#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 11: Deployment walnut-app with hardcoded env vars

NS=walnut

# This script owns namespace walnut, so recreate it to guarantee a clean,
# deterministic state. A ConfigMap or an already refactored Deployment from a
# previous exam run must never survive.
if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
for i in $(seq 1 10); do
    kubectl create namespace $NS 2> /dev/null && break
    echo "Retrying namespace creation..."
    sleep 3
done
kubectl get namespace $NS &> /dev/null || echo "ERROR: namespace $NS could not be created"

# The Deployment with hardcoded GREETING and TARGET env vars, serving both
# values on its web page
kubectl apply -f - <<EOF > /dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: walnut-app
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels:
      app: walnut-app
  template:
    metadata:
      labels:
        app: walnut-app
    spec:
      containers:
      - name: nginx
        image: nginx:1-alpine
        imagePullPolicy: IfNotPresent
        command:
        - sh
        - -c
        args:
        - |
          echo "\$GREETING \$TARGET" > /usr/share/nginx/html/index.html
          exec nginx -g 'daemon off;'
        env:
        - name: GREETING
          value: Very well welcome to
        - name: TARGET
          value: Team Cedar
        ports:
        - containerPort: 80
EOF
kubectl -n $NS rollout status deployment/walnut-app --timeout=120s > /dev/null 2>&1

echo "Setup complete for Question 11: Deployment 'walnut-app' with hardcoded env vars ready in namespace 'walnut'"
exit 0
