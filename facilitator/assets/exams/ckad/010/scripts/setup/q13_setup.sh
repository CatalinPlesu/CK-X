#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 13: Deployments api and frontend with Services in cedar

NS=cedar

# This script owns namespace cedar, so recreate it to guarantee a clean,
# deterministic state. A NetworkPolicy from a previous exam run must never
# survive.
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

# api serves on container port 80, exposed as Service port 2222
kubectl apply -f - <<EOF > /dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: $NS
spec:
  replicas: 2
  selector:
    matchLabels:
      id: api
  template:
    metadata:
      labels:
        id: api
    spec:
      containers:
      - name: api
        image: httpd:2-alpine
        imagePullPolicy: IfNotPresent
        ports:
        - containerPort: 80
EOF

# frontend serves on container port 80, exposed as Service port 80
kubectl apply -f - <<EOF > /dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: frontend
  namespace: $NS
spec:
  replicas: 6
  selector:
    matchLabels:
      id: frontend
  template:
    metadata:
      labels:
        id: frontend
    spec:
      containers:
      - name: frontend
        image: nginx:1-alpine
        imagePullPolicy: IfNotPresent
        ports:
        - containerPort: 80
EOF

kubectl apply -f - <<EOF > /dev/null
apiVersion: v1
kind: Service
metadata:
  name: api
  namespace: $NS
spec:
  type: ClusterIP
  selector:
    id: api
  ports:
  - port: 2222
    targetPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: frontend
  namespace: $NS
spec:
  type: ClusterIP
  selector:
    id: frontend
  ports:
  - port: 80
    targetPort: 80
EOF

kubectl -n $NS rollout status deployment/api --timeout=120s > /dev/null 2>&1
kubectl -n $NS rollout status deployment/frontend --timeout=120s > /dev/null 2>&1

echo "Setup complete for Question 13: Deployments 'api' (2) and 'frontend' (6) with Services ready in namespace 'cedar'"
exit 0
