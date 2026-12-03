#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 16: CRD schema validation (skeleton + widgets to create/reject)

NS=q16

# Teardown in a fixed order so reruns are deterministic.
# Delete any widgets first (only possible while the CRD exists), then the
# namespace, then the CRD itself (cluster-scoped and unaffected by ns deletion).
kubectl delete widget --all -n q16 &> /dev/null || true
kubectl delete namespace q16 --ignore-not-found=true --wait=true --timeout=60s &> /dev/null || true
kubectl delete crd widgets.q16.example.com --ignore-not-found=true &> /dev/null || true

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace q16 &> /dev/null; then
    kubectl delete namespace q16 --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace q16 &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace q16

# Make sure a CRD from a previous run is fully gone before the candidate applies it
for i in $(seq 1 15); do
    kubectl get crd widgets.q16.example.com &> /dev/null || break
    sleep 2
done

mkdir -p /opt/course/16

# CRD skeleton - the schema is INCOMPLETE on purpose: the candidate must add
# the required array on spec and the enum on color, then apply the CRD.
cat <<'EOF' > /opt/course/16/crd.yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: widgets.q16.example.com
spec:
  group: q16.example.com
  names:
    plural: widgets
    singular: widget
    kind: Widget
    shortNames:
    - wg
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
            properties:
              size:
                type: integer
              color:
                type: string
EOF

# A valid Widget the candidate must create in q16 after fixing the CRD
cat <<'EOF' > /opt/course/16/valid-widget.yaml
apiVersion: q16.example.com/v1
kind: Widget
metadata:
  name: my-widget
  namespace: q16
spec:
  size: 10
  color: red
EOF

# Negative test 1: missing required color - must be REJECTED by the API server
cat <<'EOF' > /opt/course/16/invalid-missing.yaml
apiVersion: q16.example.com/v1
kind: Widget
metadata:
  name: invalid-missing
  namespace: q16
spec:
  size: 5
EOF

# Negative test 2: color outside the enum - must be REJECTED by the API server
cat <<'EOF' > /opt/course/16/invalid-enum.yaml
apiVersion: q16.example.com/v1
kind: Widget
metadata:
  name: invalid-enum
  namespace: q16
spec:
  size: 7
  color: purple
EOF

echo "Setup complete for Question 16: environment ready in namespace 'q16'"
exit 0
