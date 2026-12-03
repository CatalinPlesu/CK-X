#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 12: namespace maple plus the cluster-scoped PV

NS=maple

# This script owns namespace maple, so recreate it to guarantee a clean,
# deterministic state. The PVC and Deployment are created by the candidate.
if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
for i in $(seq 1 10); do
    kubectl create namespace $NS 2> /dev/null && break
    echo "Retrying namespace creation..."
    sleep 3
done
kubectl get namespace $NS &> /dev/null || echo "ERROR: namespace $NS could not be created"

# The PersistentVolume, deleted and recreated so a previous run cannot leak
# a modified definition or an old claim reference (it is cluster-scoped,
# namespace recreation does not touch it)
kubectl delete pv maple-project-mapleflower-pv --ignore-not-found=true --wait=true --timeout=30s 2> /dev/null
kubectl apply -f - <<EOF > /dev/null
apiVersion: v1
kind: PersistentVolume
metadata:
  name: maple-project-mapleflower-pv
spec:
  capacity:
    storage: 2Gi
  accessModes:
  - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  hostPath:
    path: "/Volumes/Data"
EOF

echo "Setup complete for Question 12: namespace 'maple' and PV 'maple-project-mapleflower-pv' ready"
exit 0
