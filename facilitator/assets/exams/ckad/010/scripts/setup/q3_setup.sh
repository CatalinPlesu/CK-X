#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 3: Pods with type labels in oak

NS=oak

# This script owns namespace oak, so recreate it to guarantee a clean,
# deterministic state. The candidate adds protected labels and annotations,
# which must never leak into the next exam run.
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

# The Pods, 9 workers, 4 runners (two with a leftover type_old label),
# 1 test and 2 messengers. None of them starts with protected set.
for pair in \
    "0509649b worker" "1428721e worker" "1428721f worker" "4c09 worker" \
    "4c35 worker" "4fe4 worker" "afd79200c56a worker" "b667 worker" "fdb2 worker" \
    "0509649a runner" "86cda runner" "a004a runner" "a94128196 runner" \
    "43b9a test" "5555a messenger" "8d1c messenger"; do
    NAME=$(echo $pair | awk '{print $1}')
    TYPE=$(echo $pair | awk '{print $2}')
    case $NAME in
        0509649a|a94128196) OLD="    type_old: messenger" ;;
        *) OLD="" ;;
    esac
    kubectl apply -f - <<EOF > /dev/null
apiVersion: v1
kind: Pod
metadata:
  name: $NAME
  namespace: $NS
  labels:
    type: $TYPE
$OLD
spec:
  containers:
  - name: con
    image: python:3-alpine
    imagePullPolicy: IfNotPresent
    command: ["sh", "-c", "sleep 2d"]
EOF
done

echo "Setup complete for Question 3: 16 Pods with type labels ready in namespace 'oak'"
exit 0
