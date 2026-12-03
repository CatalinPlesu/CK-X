#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 7: Deployment cherry-app plus a deprecated HPA file

NS=cherry

# This script owns namespace cherry, so recreate it to guarantee a clean,
# deterministic state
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

# The Deployment the HPA will scale, with requests so utilization metrics
# have a denominator
kubectl apply -f - <<EOF > /dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cherry-app
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels:
      app: cherry-app
  template:
    metadata:
      labels:
        app: cherry-app
    spec:
      containers:
      - name: cherry-app
        image: nginx:1-alpine
        imagePullPolicy: IfNotPresent
        resources:
          requests:
            cpu: 100m
            memory: 128Mi
        ports:
        - containerPort: 80
EOF
kubectl -n $NS rollout status deployment/cherry-app --timeout=120s > /dev/null 2>&1

mkdir -p /course/7
# remove stale output from a previous run
rm -f /course/7/hpa.yaml

# The HPA file with the no longer supported apiVersion, the candidate has to
# fix it to autoscaling/v2
cat <<'EOF' > /course/7/hpa.yaml
apiVersion: autoscaling/v2beta2
kind: HorizontalPodAutoscaler
metadata:
  name: hpa-cherry
  namespace: cherry
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: cherry-app
  minReplicas: 1
  maxReplicas: 3
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 50
EOF

# A leftover HPA from a previous run must also not survive
kubectl -n $NS delete hpa hpa-cherry --ignore-not-found=true 2> /dev/null

echo "Setup complete for Question 7: Deployment 'cherry-app' ready and /course/7/hpa.yaml provided"
exit 0
