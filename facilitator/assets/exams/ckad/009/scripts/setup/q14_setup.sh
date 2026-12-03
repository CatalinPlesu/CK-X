#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 14: apache Deployment jupiter-crew-deploy with ClusterIP Service

NS=jupiter

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: jupiter-crew-deploy
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels:
      id: jupiter-crew
  template:
    metadata:
      labels:
        id: jupiter-crew
    spec:
      containers:
      - name: apache
        image: httpd:2.4-alpine
        imagePullPolicy: IfNotPresent
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: jupiter-crew-svc
  namespace: $NS
spec:
  type: ClusterIP
  selector:
    id: jupiter-crew
  ports:
  - name: 8080-80
    port: 8080
    targetPort: 80
EOF

echo "Setup complete for Question 14: Deployment 'jupiter-crew-deploy' and ClusterIP Service 'jupiter-crew-svc' ready in namespace 'jupiter'"
exit 0
