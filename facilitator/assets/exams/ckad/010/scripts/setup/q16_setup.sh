#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 16: Deployment cleaner with log file and YAML file in fir

NS=fir

# This script owns namespace fir, so recreate it to guarantee a clean,
# deterministic state. A modified Deployment from a previous exam run must
# never survive.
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

mkdir -p /course/16
# remove stale output from a previous run
rm -f /course/16/cleaner-new.yaml

# The Deployment the candidate has to extend with the logging sidecar
cat <<'EOF' > /course/16/cleaner.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cleaner
  namespace: fir
spec:
  replicas: 2
  selector:
    matchLabels:
      id: cleaner
  template:
    metadata:
      labels:
        id: cleaner
    spec:
      volumes:
      - name: logs
        emptyDir: {}
      initContainers:
      - name: init
        image: bash:5
        command: ['bash', '-c', 'echo init > /var/log/cleaner/cleaner.log']
        volumeMounts:
        - name: logs
          mountPath: /var/log/cleaner
      containers:
      - name: cleaner-con
        image: bash:5
        args: ['bash', '-c', 'while true; do echo `date`: "remove random file" >> /var/log/cleaner/cleaner.log; sleep 1; done']
        volumeMounts:
        - name: logs
          mountPath: /var/log/cleaner
EOF

kubectl -n $NS apply -f /course/16/cleaner.yaml > /dev/null
kubectl -n $NS rollout status deployment/cleaner --timeout=120s > /dev/null 2>&1

echo "Setup complete for Question 16: Deployment 'cleaner' and /course/16/cleaner.yaml ready in namespace 'fir'"
exit 0
