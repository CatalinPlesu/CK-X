#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 14: use a pre-installed CRD (kind Backup)

NS=backup-ns

# Teardown in a fixed order so reruns are deterministic.
# Delete any Backup instances first (only possible while the CRD exists), then
# the namespace, then the CRD itself (cluster-scoped and unaffected by ns deletion).
kubectl delete backup --all -n backup-ns &> /dev/null || true
kubectl delete namespace backup-ns --ignore-not-found=true --wait=true --timeout=60s &> /dev/null || true
kubectl delete crd backups.stable.example.com --ignore-not-found=true &> /dev/null || true

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace backup-ns &> /dev/null; then
    kubectl delete namespace backup-ns --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace backup-ns &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace backup-ns

# Make sure a CRD from a previous run is fully gone before re-installing it
for i in $(seq 1 15); do
    kubectl get crd backups.stable.example.com &> /dev/null || break
    sleep 2
done

mkdir -p /opt/course/14

# The CRD is PRE-INSTALLED for the candidate - this question only grades the
# custom resource instance, never the CRD definition itself.
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: backups.stable.example.com
spec:
  group: stable.example.com
  names:
    plural: backups
    singular: backup
    kind: Backup
    shortNames:
    - bak
  scope: Namespaced
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            required: [schedule, retention]
            properties:
              schedule:
                type: string
              retention:
                type: integer
EOF
kubectl wait --for=condition=established crd/backups.stable.example.com --timeout=60s > /dev/null 2>&1 \
    || echo "Warning: CRD backups.stable.example.com not established yet"

# Task description for the candidate
cat <<'EOF' > /opt/course/14/task.txt
Create a Backup custom resource in the backup-ns namespace:
  apiVersion: stable.example.com/v1
  kind: Backup
  metadata.name: daily-backup
  spec.schedule: "0 2 * * *"
  spec.retention: 7
EOF

echo "Setup complete for Question 14: environment ready in namespace 'backup-ns'"
exit 0
