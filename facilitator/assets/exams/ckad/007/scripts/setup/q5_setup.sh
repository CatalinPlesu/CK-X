#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 5: kustomize generators with rewritten references

NS=q05

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace q05 &> /dev/null; then
    kubectl delete namespace q05 --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace q05 &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace q05

# Task directory: the deployment references web-config/web-secret which only
# exist once the candidate wires up the generators in kustomization.yaml
rm -rf /opt/course/5
mkdir -p /opt/course/5
cat <<'EOF' > /opt/course/5/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  labels:
    app: web
spec:
  replicas: 1
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
      - name: web
        image: nginx:1.25
        ports:
        - containerPort: 80
        envFrom:
        - configMapRef:
            name: web-config
        volumeMounts:
        - name: web-secret-vol
          mountPath: /etc/web
          readOnly: true
      volumes:
      - name: web-secret-vol
        secret:
          secretName: web-secret
EOF
echo 'retries=3' > /opt/course/5/settings.conf

# Baseline hash so validation can detect edits to deployment.yaml
sha256sum /opt/course/5/deployment.yaml > /opt/course/5/.baseline-hashes

# Best-effort pre-pull so the graded pod starts quickly
if command -v minikube > /dev/null 2>&1 && command -v timeout > /dev/null 2>&1; then
    timeout 60 minikube image pull nginx:1.25 > /dev/null 2>&1 || true
fi

echo "Setup complete for Question 5: environment ready in namespace 'q05'"
exit 0
