#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 7: six look-alike pods in saturn, the my-happy-shop one
# is only identifiable via its annotation

NS=saturn

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

# The target namespace neptune must exist for the candidate to move the pod into
if ! kubectl get namespace neptune &> /dev/null; then
    kubectl create namespace neptune
fi

# Pod 003 is the my-happy-shop server, the others carry unrelated annotations
for i in 1 2 3 4 5 6; do
    NUM=$(printf "%03d" $i)
    case $i in
      3) DESC="this is the server for the E-Commerce System my-happy-shop" ;;
      1) DESC="internal metrics scraper" ;;
      2) DESC="legacy batch worker" ;;
      4) DESC="staging canary" ;;
      5) DESC="cron placeholder" ;;
      6) DESC="temporary debug shell host" ;;
    esac
    kubectl apply -f - <<EOF
apiVersion: v1
kind: Pod
metadata:
  name: webserver-sat-$NUM
  namespace: $NS
  annotations:
    description: "$DESC"
  labels:
    id: webserver-sat-$NUM
spec:
  containers:
  - name: webserver-sat
    image: nginx:1-alpine
    imagePullPolicy: IfNotPresent
    ports:
    - containerPort: 80
EOF
done

echo "Setup complete for Question 7: pods 'webserver-sat-001'..'webserver-sat-006' ready in namespace 'saturn'"
exit 0
