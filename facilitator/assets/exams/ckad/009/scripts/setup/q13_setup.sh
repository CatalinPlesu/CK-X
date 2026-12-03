#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 13: StorageClass moon-retain (provisioner arrives later)

NS=moon

# This script owns namespace moon (the Question 15 setup only ensures it exists),
# so recreate it to guarantee a clean, deterministic state
if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

# StorageClass with an external provisioner that does not exist yet,
# so PVCs using it stay Pending. Recreated so a previous run cannot leak
# modified definitions (it is cluster-scoped, namespace recreation does
# not touch it)
kubectl delete storageclass moon-retain --ignore-not-found=true --wait=true --timeout=30s 2> /dev/null
kubectl apply -f - <<EOF
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: moon-retain
provisioner: moon-retainer
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer
EOF

mkdir -p /course/13
# remove stale output from a previous run
rm -f /course/13/pvc-126-reason

echo "Setup complete for Question 13: StorageClass 'moon-retain' ready"
exit 0
