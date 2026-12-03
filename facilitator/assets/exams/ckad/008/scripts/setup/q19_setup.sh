#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 19: helm repos purged again (belt and braces), shop
# release installed healthy then upgraded to a broken image tag (candidate
# rolls back), plus a PV and a WRONG-storageclass PVC file to repair.

NS=q19

source "$(dirname "$0")/00_shared_charts.sh"

# Keep the repos clean - candidate-owned config must stay empty
ckx_purge_helm_repos

if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

# Package the charts (and keep the local repo serving)
ckx_chart_repo_up

# Revision 1: healthy shop (defaults: 2 replicas nginx:1.25)
helm install shop "$CKX_CHART_DIR/shop-1.0.0.tgz" -n q19 > /dev/null 2>&1
kubectl -n q19 rollout status deployment/shop-shop --timeout=180s > /dev/null 2>&1 || true

# Revision 2: broken image tag - pods crash into ImagePullBackOff
helm upgrade shop "$CKX_CHART_DIR/shop-1.0.0.tgz" --set image.tag=broken-404 -n q19 > /dev/null 2>&1

# PersistentVolume the candidate's PVC must bind to (storageClass manual)
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: v1
kind: PersistentVolume
metadata:
  name: data-pv
spec:
  capacity:
    storage: 2Gi
  accessModes:
  - ReadWriteOnce
  storageClassName: manual
  hostPath:
    path: /var/local/q19data
EOF

mkdir -p /var/local/q19data 2> /dev/null || true

# Candidate workspace with the BROKEN PVC file (wrong storageClassName)
rm -rf /opt/course/19
mkdir -p /opt/course/19/out

cat <<'EOF' > /opt/course/19/data-pvc.yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: data-pvc
  namespace: q19
spec:
  accessModes:
  - ReadWriteOnce
  storageClassName: fast
  resources:
    requests:
      storage: 1Gi
EOF

echo "Setup complete for Question 19: environment ready in namespace 'q19' (shop broken at revision 2)"
exit 0
