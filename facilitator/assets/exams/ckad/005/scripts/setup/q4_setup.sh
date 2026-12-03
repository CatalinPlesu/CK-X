#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 4: helm create + install

NS=rudder

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace rudder &> /dev/null; then
    kubectl delete namespace rudder --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace rudder &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace rudder

# Workspace for the candidate's helm chart - the candidate runs helm create,
# so any leftover chart from a previous run is removed (never pre-create it)
rm -rf /opt/course/4/my-app
mkdir -p /opt/course/4
cat <<'EOF' > /opt/course/4/README.txt
Task values for the helm chart:
  replicaCount: 2
  image.repository: nginx
  image.tag: 1.27-alpine
  service.type: ClusterIP
Install the chart as release 'rudder-app' into namespace 'rudder'.
EOF

echo "Setup complete for Question 4: environment ready in namespace 'rudder'"
exit 0
