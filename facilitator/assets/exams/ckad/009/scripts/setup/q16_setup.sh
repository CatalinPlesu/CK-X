#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 16: Deployment harvester with sidecar, wrong pull policies
# and a too-short termination grace period

NS=titan

# titan is owned by the Question 12 setup, only make sure it exists
if ! kubectl get namespace $NS &> /dev/null; then
    kubectl create namespace $NS
fi

# Remove leftovers from previous runs
kubectl -n $NS delete deployment harvester --ignore-not-found=true > /dev/null 2>&1

kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: harvester
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels:
      app: harvester
  template:
    metadata:
      labels:
        app: harvester
    spec:
      terminationGracePeriodSeconds: 30
      containers:
      - name: nginx
        image: nginx:1-alpine
        imagePullPolicy: Always
        ports:
        - containerPort: 80
      initContainers:
      - name: harvester-side
        image: bash:5
        imagePullPolicy: Always
        command: ["bash", "-c", "sleep infinity"]
        resources:
          requests:
            cpu: 10m
            memory: 20Mi
        restartPolicy: Always
EOF

echo "Setup complete for Question 16: Deployment 'harvester' with sidecar 'harvester-side' ready in namespace 'titan'"
exit 0
