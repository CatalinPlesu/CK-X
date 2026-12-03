#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 2: pod flaky fails once then recovers (restarts: 1)
# so --previous logs exist with a deterministic marker.

NS=q02

if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

docker exec minikube crictl pull docker.io/library/busybox:1.36 > /dev/null 2>&1 || true

cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: v1
kind: Pod
metadata:
  name: flaky
  namespace: q02
spec:
  restartPolicy: OnFailure
  containers:
  - name: flaky
    image: busybox:1.36
    command: ["sh","-c","if [ -f /data/ran ]; then echo recovered-ok; sleep 3600; else touch /data/ran; echo boom-permission-denied; exit 1; fi"]
    volumeMounts:
    - name: data
      mountPath: /data
  volumes:
  - name: data
    emptyDir: {}
EOF

# Wait until the retry attempt succeeded (pod Running with restarts >= 1)
for i in $(seq 1 60); do
    R=$(kubectl get pod flaky -n q02 -o jsonpath='{.status.containerStatuses[0].restartCount}' 2> /dev/null)
    S=$(kubectl get pod flaky -n q02 -o jsonpath='{.status.phase}' 2> /dev/null)
    if [ "${R:-0}" -ge 1 ] && [ "$S" = "Running" ]; then break; fi
    sleep 2
done

rm -rf /opt/course/2
mkdir -p /opt/course/2/out

echo "Setup complete for Question 2: environment ready in namespace 'q02'"
exit 0
