#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 11: a working certificate operator driven through its
# Cert CRD. Setup installs SA/RBAC/CRD/controller, pre-flights the reconcile
# loop with a scratch Cert, then removes the scratch objects so the
# candidate starts clean with a PROVEN-working operator.

NS=q11
CRD=certs.q11.exam.example.com

# Teardown in a fixed order so reruns are deterministic.
# Delete any Certs first (only possible while the CRD is served), then the
# namespace (takes SA, RBAC, Deployment, Secrets with it), then the CRD.
kubectl delete certs --all -n q11 &> /dev/null || true
kubectl delete namespace q11 --ignore-not-found=true --wait=true --timeout=60s &> /dev/null || true
kubectl delete crd certs.q11.exam.example.com --ignore-not-found=true &> /dev/null || true

# Wait until the namespace is fully gone (avoids Terminating races on reruns)
for i in $(seq 1 30); do
    kubectl get namespace q11 &> /dev/null || break
    sleep 2
done
kubectl create namespace q11

for i in $(seq 1 15); do
    kubectl get crd certs.q11.exam.example.com &> /dev/null || break
    sleep 2
done

mkdir -p /opt/course/11/out

# ServiceAccount + Role + RoleBinding for the controller.
# NOTE: the status patch goes to the certs/status SUBRESOURCE, so the Role
# must list certs/status explicitly.
cat <<'EOF' | kubectl apply -f -
apiVersion: v1
kind: ServiceAccount
metadata:
  name: cert-operator
  namespace: q11
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: cert-operator
  namespace: q11
rules:
- apiGroups: ["q11.exam.example.com"]
  resources: ["certs", "certs/status"]
  verbs: ["get", "list", "watch", "create", "update", "patch"]
- apiGroups: [""]
  resources: ["secrets"]
  verbs: ["get", "list", "watch", "create", "update", "patch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: cert-operator
  namespace: q11
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: cert-operator
subjects:
- kind: ServiceAccount
  name: cert-operator
  namespace: q11
---
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: certs.q11.exam.example.com
spec:
  group: q11.exam.example.com
  names:
    plural: certs
    singular: cert
    kind: Cert
  scope: Namespaced
  versions:
  - name: v1
    served: true
    storage: true
    subresources:
      status: {}
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            required:
            - hosts
            properties:
              hosts:
                type: array
                items:
                  type: string
              days:
                type: integer
                default: 30
          status:
            type: object
            properties:
              phase:
                type: string
EOF

# The controller itself: a plain kubectl loop in a single container.
# NOTE: bitnami moved its images to 'bitnamilegacy' on Docker Hub, so the
# pinned tag is bitnamilegacy/kubectl:1.31.4-debian-12-r1 (kubectl 1.31,
# minideb-based, /bin/sh available, no jq).
# POSIX sh only - the comma-join is done with pure shell parameter
# expansion. It patches status via --subresource=status.
cat <<'EOF' | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cert-operator
  namespace: q11
  labels:
    app: cert-operator
spec:
  replicas: 1
  selector:
    matchLabels:
      app: cert-operator
  template:
    metadata:
      labels:
        app: cert-operator
    spec:
      serviceAccountName: cert-operator
      containers:
      - name: controller
        image: bitnamilegacy/kubectl:1.31.4-debian-12-r1
        command: ["/bin/sh", "-c"]
        args:
        - |
          while true; do
            for cr in $(kubectl get certs -n q11 -o name 2>/dev/null); do
              name=${cr#*/}
              phase=$(kubectl get cert "$name" -n q11 -o jsonpath='{.status.phase}' 2>/dev/null)
              if [ "$phase" != "Ready" ]; then
                hosts=$(kubectl get cert "$name" -n q11 -o jsonpath='{.spec.hosts[*]}' 2>/dev/null)
                joined=""
                for h in $hosts; do
                  joined="$joined$h,"
                done
                hosts=${joined%,}
                days=$(kubectl get cert "$name" -n q11 -o jsonpath='{.spec.days}' 2>/dev/null)
                kubectl create secret generic "$name-tls" -n q11 --from-literal=hosts="$hosts" --dry-run=client -o yaml 2>/dev/null | kubectl apply -f - >/dev/null 2>&1
                kubectl annotate secret "$name-tls" -n q11 "exam/expires-days=$days" --overwrite >/dev/null 2>&1
                kubectl patch cert "$name" -n q11 --subresource=status --type=merge -p '{"status":{"phase":"Ready"}}' >/dev/null 2>&1
              fi
            done
            sleep 2
          done
EOF

# Wait for the CRD to be Established
for i in $(seq 1 30); do
    if [ "$(kubectl get crd certs.q11.exam.example.com -o jsonpath='{.status.conditions[?(@.type=="Established")].status}' 2>/dev/null)" = "True" ]; then
        break
    fi
    sleep 2
done

# Wait for the controller pod (image pull on first run can take a while)
if ! kubectl wait --for=condition=Available deployment/cert-operator -n q11 --timeout=300s &> /dev/null; then
    echo "Error: cert-operator deployment never became Available in q11"
    kubectl get pods -n q11 2>&1
    exit 1
fi

# Pre-flight: prove the reconcile loop end-to-end with a scratch Cert
# (days OMITTED so the API-server default 30 is exercised too).
cat <<'EOF' | kubectl apply -f - >/dev/null
apiVersion: q11.exam.example.com/v1
kind: Cert
metadata:
  name: preflight
  namespace: q11
spec:
  hosts:
  - preflight.example.com
EOF

PREFLIGHT_OK=""
for i in $(seq 1 45); do
    PHASE=$(kubectl get cert preflight -n q11 -o jsonpath='{.status.phase}' 2>/dev/null)
    HOSTS=$(kubectl get secret preflight-tls -n q11 -o jsonpath='{.data.hosts}' 2>/dev/null | base64 -d)
    DAYS=$(kubectl get secret preflight-tls -n q11 -o jsonpath='{.metadata.annotations.exam/expires-days}' 2>/dev/null)
    if [ "$PHASE" = "Ready" ] && [ "$HOSTS" = "preflight.example.com" ] && [ "$DAYS" = "30" ]; then
        PREFLIGHT_OK=1
        break
    fi
    sleep 2
done

if [ -z "$PREFLIGHT_OK" ]; then
    echo "Error: pre-flight Cert never reached phase Ready with a reconciled Secret"
    kubectl get certs -n q11 -o yaml 2>&1 | head -30
    kubectl logs -n q11 -l app=cert-operator --tail=20 2>&1
    exit 1
fi

# Remove the scratch objects so the candidate starts clean. The controller
# never deletes Secrets, so delete it explicitly and wait for it to be gone.
kubectl delete cert preflight -n q11 --ignore-not-found=true &> /dev/null
kubectl delete secret preflight-tls -n q11 --ignore-not-found=true &> /dev/null
for i in $(seq 1 15); do
    kubectl get secret preflight-tls -n q11 &> /dev/null || break
    sleep 2
done

echo "Setup complete for Question 11: environment ready in namespace 'q11'"
exit 0
