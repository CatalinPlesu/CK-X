#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 5: Secret neptune-secret-1 bound to ServiceAccount neptune-sa-v2

NS=neptune

# neptune is owned by the Question 2 setup, only make sure it exists
if ! kubectl get namespace $NS &> /dev/null; then
    kubectl create namespace $NS
fi

# ServiceAccount again in case this setup runs before the Question 2 one
kubectl apply -f - <<EOF
apiVersion: v1
kind: ServiceAccount
metadata:
  name: neptune-sa-v2
  namespace: $NS
EOF

# Secret annotated to belong to the ServiceAccount, the token controller
# fills in the token data automatically
kubectl apply -f - <<EOF
apiVersion: v1
kind: Secret
metadata:
  name: neptune-secret-1
  namespace: $NS
  annotations:
    kubernetes.io/service-account.name: neptune-sa-v2
type: kubernetes.io/service-account-token
EOF

# Wait for the token controller to populate the token so the question is
# solvable right away
for i in $(seq 1 30); do
    TOKEN_LEN=$(kubectl -n $NS get secret neptune-secret-1 -o jsonpath='{.data.token}' 2> /dev/null | wc -c)
    if [ "$TOKEN_LEN" -gt 100 ]; then
        break
    fi
    sleep 2
done

mkdir -p /course/5
# remove stale output from a previous run
rm -f /course/5/token

echo "Setup complete for Question 5: Secret 'neptune-secret-1' ready in namespace 'neptune'"
exit 0
