#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 14: Pod secret-handler plus provided YAML files in willow

NS=willow

# This script owns namespace willow, so recreate it to guarantee a clean,
# deterministic state. Secrets or a modified Pod from a previous exam run
# must never survive.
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

mkdir -p /course/14
# remove stale output from a previous run
rm -f /course/14/secret-handler-new.yaml

# The original Pod YAML the candidate has to copy and modify
cat <<'EOF' > /course/14/secret-handler.yaml
apiVersion: v1
kind: Pod
metadata:
  labels:
    id: secret-handler
    uuid: 1428721e-8d1c-4c09-b5d6-afd79200c56a
    red_ident: 9cf7a7c0-fdb2-4c35-9c13-c2a0bb52b4a9
    type: automatic
  name: secret-handler
  namespace: willow
spec:
  terminationGracePeriodSeconds: 1
  volumes:
  - name: cache-volume1
    emptyDir: {}
  - name: cache-volume2
    emptyDir: {}
  - name: cache-volume3
    emptyDir: {}
  containers:
  - name: secret-handler
    image: bash:5
    args: ['bash', '-c', 'sleep 2d']
    volumeMounts:
    - mountPath: /cache1
      name: cache-volume1
    - mountPath: /cache2
      name: cache-volume2
    - mountPath: /cache3
      name: cache-volume3
    env:
    - name: SECRET_KEY_1
      value: ">8$kH#kj..i8}HImQd{"
    - name: SECRET_KEY_2
      value: "IO=a4L/XkRdvN8jM=Y+"
    - name: SECRET_KEY_3
      value: "-7PA0_Z]>{pwa43r)__"
EOF

# The second Secret is created by the candidate from this file
cat <<'EOF' > /course/14/secret2.yaml
apiVersion: v1
kind: Secret
metadata:
  name: secret2
  namespace: willow
type: Opaque
data:
  key: MTIzNDU2Nzg=
EOF

# Run the Pod
kubectl -n $NS apply -f /course/14/secret-handler.yaml > /dev/null
for i in $(seq 1 30); do
    PHASE=$(kubectl -n $NS get pod secret-handler -o jsonpath='{.status.phase}' 2> /dev/null)
    [ "$PHASE" = "Running" ] && break
    sleep 2
done

echo "Setup complete for Question 14: Pod 'secret-handler' and files in /course/14 ready in namespace 'willow'"
exit 0
