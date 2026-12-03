#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 3: kustomize configMapGenerator + secretGenerator workspace

NS=kustgen

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace kustgen &> /dev/null; then
    kubectl delete namespace kustgen --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace kustgen &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace kustgen

# Candidate workspace (clear any stale answer from a previous run)
rm -rf /opt/course/3
mkdir -p /opt/course/3
cat <<'EOF' > /opt/course/3/config.properties
mode=production
EOF
cat <<'EOF' > /opt/course/3/README.txt
Kustomize generator drill
=========================

Create a kustomization.yaml in this directory (/opt/course/3) that uses
kustomize GENERATORS:

1. a configMapGenerator named app-config fed from BOTH:
   - the literal APP_ENV=production
   - the file config.properties in this directory
2. a secretGenerator named db-secret fed from:
   - the literal DB_PASS=supersecret

You do NOT need to apply anything to the cluster.
Your work renders with:
    kubectl kustomize /opt/course/3
and that command must exit cleanly.
EOF

echo "Setup complete for Question 3: environment ready in namespace 'kustgen'"
exit 0
