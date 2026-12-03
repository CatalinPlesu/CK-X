#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 15: constrained namespace cedar-limited with LimitRange,
# ResourceQuota and Deployment reporter

NS=cedar-limited

# This script owns namespace cedar-limited, so recreate it to guarantee a
# clean, deterministic state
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

# LimitRange: containers without explicit resources get 20m/20Mi requests
# and limits, and nothing above 20m/20Mi per container is allowed
kubectl apply -f - <<EOF > /dev/null
apiVersion: v1
kind: LimitRange
metadata:
  name: cedar-bounds
  namespace: $NS
spec:
  limits:
  - default:
      cpu: 20m
      memory: 20Mi
    defaultRequest:
      cpu: 20m
      memory: 20Mi
    max:
      cpu: 20m
      memory: 20Mi
    type: Container
EOF

# ResourceQuota: room for exactly the current 2 Pods, scaling to 4 fails
kubectl apply -f - <<EOF > /dev/null
apiVersion: v1
kind: ResourceQuota
metadata:
  name: cedar-quota
  namespace: $NS
spec:
  hard:
    requests.cpu: 40m
    requests.memory: 40Mi
EOF

# The Deployment without explicit resources, so the LimitRange defaults
# (20m/20Mi) apply and the quota is fully used
kubectl apply -f - <<EOF > /dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: reporter
  namespace: $NS
spec:
  replicas: 2
  selector:
    matchLabels:
      app: reporter
  template:
    metadata:
      labels:
        app: reporter
    spec:
      containers:
      - name: reporter
        image: nginx:1-alpine
        imagePullPolicy: IfNotPresent
        ports:
        - containerPort: 80
EOF
kubectl -n $NS rollout status deployment/reporter --timeout=120s > /dev/null 2>&1

echo "Setup complete for Question 15: LimitRange 'cedar-bounds', ResourceQuota 'cedar-quota' and Deployment 'reporter' ready in namespace 'cedar-limited'"
exit 0
