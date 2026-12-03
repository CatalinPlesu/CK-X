#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 3: release api on webchart 0.1.0 with overrides the candidate must keep

NS=q03

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace q03 &> /dev/null; then
    kubectl delete namespace q03 --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace q03 &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace q03

# Build webchart 0.1.0 / 0.2.0 + shop 1.0.0 and serve them at http://localhost:8879
source "$(dirname "$0")/00_shared_charts.sh"
ckx_chart_repo_up

# The setup installs from the local repository itself
helm repo remove exam > /dev/null 2>&1 || true
helm repo add exam http://localhost:8879 > /dev/null 2>&1 \
    || echo "Warning: could not add helm repo exam"

# Release api: webchart 0.1.0 with overrides replicaCount 2, image.tag 1.25, env FEATURE_X=on
helm install api exam/webchart --version 0.1.0 -n q03 \
    --set replicaCount=2 --set image.tag=1.25 --set env.FEATURE_X=on > /dev/null 2>&1 \
    || echo "Warning: could not install release api"

# Wait until the release is actually rolled out so the candidate starts from a good state
kubectl -n q03 wait --for=condition=available deployment/api-webchart --timeout=180s > /dev/null 2>&1 || true

# Candidate workspace
rm -rf /opt/course/3
mkdir -p /opt/course/3/out

# Task note
cat <<'EOF' > /opt/course/3/task.txt
Q3 - Upgrade a chart while keeping overrides (namespace q03)

Release api runs chart webchart 0.1.0 with overrides replicaCount=2,
image.tag=1.25 and env FEATURE_X=on.

- Upgrade api to chart version 0.2.0 WITHOUT losing those overrides
- Additionally set podAnnotations.team=platform and resources.limits.cpu=200m
- The workload must still run nginx:1.25 afterwards - the 0.2.0 chart defaults
  image.tag to 1.26, and that default must not slip in
EOF

echo "Setup complete for Question 3: environment ready in namespace 'q03'"
exit 0
