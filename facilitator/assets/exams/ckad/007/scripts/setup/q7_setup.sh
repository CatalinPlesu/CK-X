#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 7: repair a broken kustomization (three planted faults)

NS=q07

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace q07 &> /dev/null; then
    kubectl delete namespace q07 --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace q07 &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace q07

# Task directory: two healthy manifests plus a BROKEN kustomization.
# Faults: (1) resources lists deploy.yaml, the real file is deployment.yaml
#         (2) the replicas transformer is misspelled as replica:
#         (3) the patch targets Deployment webapp, the real name is web
rm -rf /opt/course/7
mkdir -p /opt/course/7
cat <<'EOF' > /opt/course/7/deployment.yaml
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
EOF
cat <<'EOF' > /opt/course/7/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: web
  labels:
    app: web
spec:
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
EOF
cat <<'EOF' > /opt/course/7/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: q07
resources:
  - deploy.yaml
  - service.yaml
replica:
- name: web
  count: 2
images:
- name: nginx
  newTag: "1.26"
commonLabels:
  team: blue
patches:
- patch: |-
    apiVersion: apps/v1
    kind: Deployment
    metadata:
      name: webapp
    spec:
      template:
        spec:
          containers:
          - name: web
            env:
            - name: LOG
              value: debug
EOF

# Baseline hashes so validation can detect edits to the two manifests
sha256sum /opt/course/7/deployment.yaml /opt/course/7/service.yaml > /opt/course/7/.baseline-hashes

# Best-effort pre-pull so the graded pods start quickly (fix bumps to 1.26)
if command -v minikube > /dev/null 2>&1 && command -v timeout > /dev/null 2>&1; then
    timeout 60 minikube image pull nginx:1.25 > /dev/null 2>&1 || true
    timeout 60 minikube image pull nginx:1.26 > /dev/null 2>&1 || true
fi

echo "Setup complete for Question 7: environment ready in namespace 'q07'"
exit 0
