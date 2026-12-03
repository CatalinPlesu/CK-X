#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 10: pre-installed Database CRD + a deliberately
# REJECTED Database manifest that the candidate must fix in place

NS=q10
CRD=databases.q10.exam.example.com

# Teardown in a fixed order so reruns are deterministic.
# Delete any Databases first (only possible while the CRD is served), then
# the namespace, then the CRD itself (cluster-scoped).
kubectl delete databases --all -n q10 &> /dev/null || true
kubectl delete namespace q10 --ignore-not-found=true --wait=true --timeout=60s &> /dev/null || true
kubectl delete crd databases.q10.exam.example.com --ignore-not-found=true &> /dev/null || true

# Wait until the namespace is fully gone (avoids Terminating races on reruns)
for i in $(seq 1 30); do
    kubectl get namespace q10 &> /dev/null || break
    sleep 2
done
kubectl create namespace q10

for i in $(seq 1 15); do
    kubectl get crd databases.q10.exam.example.com &> /dev/null || break
    sleep 2
done

mkdir -p /opt/course/10/out

# The CRD ships pre-installed and correct - the candidate must NOT edit it.
# Schema: engine enum, storage pattern, replicas minimum 1 with default 1.
cat <<'EOF' | kubectl apply -f -
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: databases.q10.exam.example.com
spec:
  group: q10.exam.example.com
  names:
    plural: databases
    singular: database
    kind: Database
    shortNames:
    - db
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
            required:
            - engine
            - storage
            properties:
              engine:
                type: string
                enum:
                - postgres
                - mysql
                - mariadb
              storage:
                type: string
                pattern: '^[0-9]+Gi$'
              replicas:
                type: integer
                minimum: 1
                default: 1
EOF

# Wait for the CRD to be Established so the candidate can apply immediately
for i in $(seq 1 30); do
    if [ "$(kubectl get crd databases.q10.exam.example.com -o jsonpath='{.status.conditions[?(@.type=="Established")].status}' 2>/dev/null)" = "True" ]; then
        break
    fi
    sleep 2
done

# The manifest the candidate receives - rejected for THREE reasons:
# engine postgresql (outside the enum), storage 10GB (fails ^[0-9]+Gi$),
# replicas 0 (below minimum 1)
cat <<'EOF' > /opt/course/10/orders-db.yaml
apiVersion: q10.exam.example.com/v1
kind: Database
metadata:
  name: orders-db
  namespace: q10
spec:
  engine: postgresql
  storage: 10GB
  replicas: 0
EOF

echo "Setup complete for Question 10: environment ready in namespace 'q10'"
exit 0
