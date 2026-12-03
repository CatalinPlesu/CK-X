#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 9: Service manager-api-svc in pine with a broken selector

NS=pine

# This script owns namespace pine, so recreate it to guarantee a clean,
# deterministic state. A fixed selector from a previous exam run must never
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

# The backing Deployment. Its Pods carry label id=manager-api-pod, the
# Service below selects a label that no Pod has
kubectl apply -f - <<EOF > /dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: manager-api-deployment
  namespace: $NS
spec:
  replicas: 4
  selector:
    matchLabels:
      app: manager-api
  template:
    metadata:
      labels:
        app: manager-api
        id: manager-api-pod
    spec:
      containers:
      - name: manager-api
        image: nginx:1-alpine
        imagePullPolicy: IfNotPresent
        ports:
        - containerPort: 80
EOF
kubectl -n $NS rollout status deployment/manager-api-deployment --timeout=120s > /dev/null 2>&1

# The misconfigured Service: selector points at the deployment name instead
# of the Pod label, so it has no endpoints
kubectl apply -f - <<EOF > /dev/null
apiVersion: v1
kind: Service
metadata:
  name: manager-api-svc
  namespace: $NS
  labels:
    app: manager-api-svc
spec:
  type: ClusterIP
  selector:
    id: manager-api-deployment
  ports:
  - name: 4444-80
    port: 4444
    protocol: TCP
    targetPort: 80
EOF

echo "Setup complete for Question 9: Deployment 'manager-api-deployment' and misconfigured Service 'manager-api-svc' ready in namespace 'pine'"
exit 0
