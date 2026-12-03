#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 18: PURGE every helm repository (candidate + root) so
# the candidate must add Bitnami themselves, serve the local chart repo,
# and seed a stuck pending-install release in q18.

NS=q18

source "$(dirname "$0")/00_shared_charts.sh"

# Wipe ALL configured helm repositories - the candidate adds their own
ckx_purge_helm_repos

if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

# Build + serve the local charts (webchart 0.1.0/0.2.0, shop 1.0.0)
ckx_chart_repo_up

# Seed the stuck release: webchart with a nonexistent image tag and --wait,
# so the release hangs in pending-install for the duration of the exam.
# Installed via direct chart path - no repository config needed for this.
nohup helm install stuck-release "$CKX_CHART_DIR/webchart-0.2.0.tgz" \
    --set image.tag=missing-404 \
    --set replicaCount=1 \
    --wait --timeout 10000m \
    -n q18 > /tmp/ckx-stuck-release.log 2>&1 &
disown 2> /dev/null || true

sleep 3

rm -rf /opt/course/18
mkdir -p /opt/course/18/out

echo "Setup complete for Question 18: environment ready in namespace 'q18' (helm repos purged, stuck-release seeded)"
exit 0
