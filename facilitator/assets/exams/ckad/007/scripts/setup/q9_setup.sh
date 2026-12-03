#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 9: CRD with schema, defaults, printer columns + Widgets
# The candidate writes the CRD themselves; setup only guarantees a clean
# slate and drops the server-side dry-run probe manifests used by validation.

NS=q09
CRD=widgets.q09.exam.example.com

# Teardown in a fixed order so reruns are deterministic.
# Delete any Widgets first (only possible while the CRD is served), then the
# namespace, then the CRD itself (cluster-scoped and unaffected by ns deletion).
kubectl delete widgets --all -n q09 &> /dev/null || true
kubectl delete namespace q09 --ignore-not-found=true --wait=true --timeout=60s &> /dev/null || true
kubectl delete crd widgets.q09.exam.example.com --ignore-not-found=true &> /dev/null || true

# Wait until the namespace is fully gone (avoids Terminating races on reruns)
for i in $(seq 1 30); do
    kubectl get namespace q09 &> /dev/null || break
    sleep 2
done
kubectl create namespace q09

# Make sure a stale CRD from a previous run is fully gone before the
# candidate applies their own
for i in $(seq 1 15); do
    kubectl get crd widgets.q09.exam.example.com &> /dev/null || break
    sleep 2
done

mkdir -p /opt/course/9/.probes

# Probe 1: ONLY the size maximum is violated (color stays valid) - the API
# server must reject it under the candidate's CRD. Validation uses these
# with `kubectl apply --dry-run=server`, so nothing is ever persisted.
cat <<'EOF' > /opt/course/9/.probes/probe-size.yaml
apiVersion: q09.exam.example.com/v1
kind: Widget
metadata:
  name: probe-size
  namespace: q09
spec:
  size: 11
  color: red
EOF

# Probe 2: ONLY the color enum is violated (size stays valid)
cat <<'EOF' > /opt/course/9/.probes/probe-color.yaml
apiVersion: q09.exam.example.com/v1
kind: Widget
metadata:
  name: probe-color
  namespace: q09
spec:
  size: 2
  color: purple
EOF

echo "Setup complete for Question 9: environment ready in namespace 'q09'"
exit 0
