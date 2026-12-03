#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 14: probe triage across qa + production and a
# crashlooping payments deployment in qa.

NS=q14

if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

for NSX in qa production; do
    if kubectl get namespace $NSX &> /dev/null; then
        kubectl delete namespace $NSX --ignore-not-found=true --wait=true --timeout=60s
        for i in $(seq 1 30); do
            kubectl get namespace $NSX &> /dev/null || break
            sleep 2
        done
    fi
    kubectl create namespace $NSX
done

docker exec minikube crictl pull docker.io/library/busybox:1.36 > /dev/null 2>&1 || true
docker exec minikube crictl pull docker.io/library/nginx:1.27-alpine > /dev/null 2>&1 || true

# qa: healthy probe pod, broken probe pod, crashlooping deployment
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: v1
kind: Pod
metadata:
  name: probe-ok-1
  namespace: qa
  labels:
    app: probe-ok-1
spec:
  containers:
  - name: app
    image: busybox:1.36
    command: ["sh","-c","sleep 3600"]
    livenessProbe:
      exec:
        command: ["ls","/"]
      initialDelaySeconds: 5
      periodSeconds: 10
---
apiVersion: v1
kind: Pod
metadata:
  name: probe-bad-1
  namespace: qa
  labels:
    app: probe-bad-1
spec:
  containers:
  - name: app
    image: busybox:1.36
    command: ["sh","-c","sleep 3600"]
    livenessProbe:
      exec:
        command: ["false"]
      initialDelaySeconds: 5
      periodSeconds: 10
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments
  namespace: qa
  labels:
    app: payments
spec:
  replicas: 1
  selector:
    matchLabels:
      app: payments
  template:
    metadata:
      labels:
        app: payments
    spec:
      containers:
      - name: pay
        image: busybox:1.36
        command: ["sh","-c","sleep 2; exit 1"]
EOF

# production: healthy probe pod, broken probe pod
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: v1
kind: Pod
metadata:
  name: probe-ok-2
  namespace: production
  labels:
    app: probe-ok-2
spec:
  containers:
  - name: app
    image: busybox:1.36
    command: ["sh","-c","sleep 3600"]
    livenessProbe:
      exec:
        command: ["ls","/"]
      initialDelaySeconds: 5
      periodSeconds: 10
---
apiVersion: v1
kind: Pod
metadata:
  name: probe-bad-2
  namespace: production
  labels:
    app: probe-bad-2
spec:
  containers:
  - name: app
    image: busybox:1.36
    command: ["sh","-c","sleep 3600"]
    livenessProbe:
      exec:
        command: ["false"]
      initialDelaySeconds: 5
      periodSeconds: 10
EOF

# Give the broken probes time to record at least one failure
sleep 15

rm -rf /opt/course/14
mkdir -p /opt/course/14/out

echo "Setup complete for Question 14: environment ready (qa + production)"
exit 0
