#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 9: single Pod holy-api plus its template file

NS=pluto

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: holy-api
  namespace: pluto
  labels:
    id: holy-api
spec:
  containers:
  - name: holy-api-container
    image: nginx:1-alpine
    imagePullPolicy: IfNotPresent
    env:
    - name: CACHE_KEY_1
      value: "b&MTCi0=[T66RXm!jO@"
    - name: CACHE_KEY_2
      value: "PCAILGej5Ld@Q%{Q1=#"
    - name: CACHE_KEY_3
      value: "2qz-]2OJlWDSTn_;RFQ"
    volumeMounts:
    - name: cache-volume1
      mountPath: /cache1
    - name: cache-volume2
      mountPath: /cache2
    - name: cache-volume3
      mountPath: /cache3
  volumes:
  - name: cache-volume1
    emptyDir: {}
  - name: cache-volume2
    emptyDir: {}
  - name: cache-volume3
    emptyDir: {}
EOF

# Pod template the candidate converts into a Deployment
mkdir -p /course/9
# remove stale output from a previous run
rm -f /course/9/holy-api-deployment.yaml
cat <<'EOF' > /course/9/holy-api-pod.yaml
apiVersion: v1
kind: Pod
metadata:
  name: holy-api
  namespace: pluto
  labels:
    id: holy-api
spec:
  containers:
  - name: holy-api-container
    image: nginx:1-alpine
    imagePullPolicy: IfNotPresent
    env:
    - name: CACHE_KEY_1
      value: "b&MTCi0=[T66RXm!jO@"
    - name: CACHE_KEY_2
      value: "PCAILGej5Ld@Q%{Q1=#"
    - name: CACHE_KEY_3
      value: "2qz-]2OJlWDSTn_;RFQ"
    volumeMounts:
    - name: cache-volume1
      mountPath: /cache1
    - name: cache-volume2
      mountPath: /cache2
    - name: cache-volume3
      mountPath: /cache3
  volumes:
  - name: cache-volume1
    emptyDir: {}
  - name: cache-volume2
    emptyDir: {}
  - name: cache-volume3
    emptyDir: {}
EOF

echo "Setup complete for Question 9: Pod 'holy-api' and /course/9/holy-api-pod.yaml ready in namespace 'pluto'"
exit 0
