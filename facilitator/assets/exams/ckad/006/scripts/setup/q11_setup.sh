#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 11: init container waiting on DNS + Job

NS=initjob

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace initjob &> /dev/null; then
    kubectl delete namespace initjob --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace initjob &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace initjob

# The Service the init container waits for. Its selector matches nothing, but a
# ClusterIP service gets its DNS record regardless of endpoints, so nslookup
# succeeds as soon as the record is published - the "blocks until resolvable"
# behavior is graded structurally on the init container's command.
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: v1
kind: Service
metadata:
  name: db-service
  namespace: initjob
  labels:
    app: db
spec:
  selector:
    app: db
  ports:
  - name: http
    port: 80
    targetPort: 80
EOF

# Workspace for the candidate
mkdir -p /opt/course/11

echo "Setup complete for Question 11: environment ready in namespace 'initjob'"
exit 0
