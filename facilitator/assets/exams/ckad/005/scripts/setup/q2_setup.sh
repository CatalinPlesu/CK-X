#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 2: kustomize generators (configMapGenerator + secretGenerator)

NS=rigging

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace rigging &> /dev/null; then
    kubectl delete namespace rigging --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace rigging &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace rigging

# Scaffold the data files; the candidate writes the kustomization.yaml themselves
mkdir -p /opt/course/2
cat <<'EOF' > /opt/course/2/app.properties
mode=rigging
replicas-note=gen
EOF
cat <<'EOF' > /opt/course/2/creds.txt
password=rigpass
EOF

echo "Setup complete for Question 2: environment ready in namespace 'rigging'"
exit 0
