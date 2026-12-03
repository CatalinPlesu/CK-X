#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 4: kustomize base (deployment myapp) awaiting an overlay/patch

NS=kustover

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace kustover &> /dev/null; then
    kubectl delete namespace kustover --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace kustover &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace kustover

# Candidate workspace with the base deployment and its bare kustomization
# (clear any stale answer from a previous run)
rm -rf /opt/course/4
mkdir -p /opt/course/4
cat <<'EOF' > /opt/course/4/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: myapp
  labels:
    app: myapp
spec:
  replicas: 1
  selector:
    matchLabels:
      app: myapp
  template:
    metadata:
      labels:
        app: myapp
    spec:
      containers:
      - name: main
        image: localhost:5000/myapp:v1
EOF
cat <<'EOF' > /opt/course/4/kustomization.yaml
resources:
- deployment.yaml
EOF

echo "Setup complete for Question 4: environment ready in namespace 'kustover'"
exit 0
