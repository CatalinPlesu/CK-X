#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 8: Deployment api-new-c32 in aspen, broken revision 5
# with a misspelled image, history of 5 revisions

NS=aspen

# aspen is owned by the Question 5 setup, only make sure it exists
if ! kubectl get namespace $NS &> /dev/null; then
    for i in $(seq 1 10); do
    kubectl create namespace $NS 2> /dev/null && break
    echo "Retrying namespace creation..."
    sleep 3
done
kubectl get namespace $NS &> /dev/null || echo "ERROR: namespace $NS could not be created"
fi

# Remove an api-new-c32 a previous exam run may have left behind
kubectl -n $NS delete deployment api-new-c32 --ignore-not-found=true --wait=true --timeout=60s 2> /dev/null

# Revision 1: the working starting point, no change-cause
kubectl apply -f - <<EOF > /dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-new-c32
  namespace: $NS
  labels:
    id: api-new-c32
spec:
  replicas: 3
  selector:
    matchLabels:
      id: api-new-c32
  template:
    metadata:
      labels:
        id: api-new-c32
        version: v1
    spec:
      containers:
      - name: nginx
        image: nginx:1-alpine
        imagePullPolicy: IfNotPresent
        ports:
        - containerPort: 80
EOF
kubectl -n $NS rollout status deployment/api-new-c32 --timeout=120s > /dev/null 2>&1

# Revision 2: a change with change-cause, image still fine
kubectl apply -f - <<EOF > /dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-new-c32
  namespace: $NS
  labels:
    id: api-new-c32
  annotations:
    kubernetes.io/change-cause: kubectl edit deployment api-new-c32 --namespace=aspen
spec:
  replicas: 3
  selector:
    matchLabels:
      id: api-new-c32
  template:
    metadata:
      labels:
        id: api-new-c32
        version: v2
    spec:
      containers:
      - name: nginx
        image: nginx:1-alpine
        imagePullPolicy: IfNotPresent
        env:
        - name: RELEASE
          value: v2
        ports:
        - containerPort: 80
EOF
kubectl -n $NS rollout status deployment/api-new-c32 --timeout=120s > /dev/null 2>&1

# Revision 3: another change with change-cause, image still fine
kubectl apply -f - <<EOF > /dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-new-c32
  namespace: $NS
  labels:
    id: api-new-c32
  annotations:
    kubernetes.io/change-cause: kubectl edit deployment api-new-c32 --namespace=aspen
spec:
  replicas: 3
  selector:
    matchLabels:
      id: api-new-c32
  template:
    metadata:
      labels:
        id: api-new-c32
        version: v3
    spec:
      containers:
      - name: nginx
        image: nginx:1-alpine
        imagePullPolicy: IfNotPresent
        env:
        - name: RELEASE
          value: v3
        ports:
        - containerPort: 80
EOF
kubectl -n $NS rollout status deployment/api-new-c32 --timeout=120s > /dev/null 2>&1

# Revision 4: the newest known good revision the candidate has to roll back to
kubectl apply -f - <<EOF > /dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-new-c32
  namespace: $NS
  labels:
    id: api-new-c32
  annotations:
    kubernetes.io/change-cause: kubectl edit deployment api-new-c32 --namespace=aspen
spec:
  replicas: 3
  selector:
    matchLabels:
      id: api-new-c32
  template:
    metadata:
      labels:
        id: api-new-c32
        version: v4
    spec:
      containers:
      - name: nginx
        image: nginx:1-alpine
        imagePullPolicy: IfNotPresent
        ports:
        - containerPort: 80
EOF
kubectl -n $NS rollout status deployment/api-new-c32 --timeout=120s > /dev/null 2>&1

# Revision 5: the broken current revision with the misspelled image. The
# Recreate strategy scales the old Pods down first, so the Deployment shows
# 0/3 with all Pods stuck in ImagePullBackOff like in the original simulator
kubectl apply -f - <<EOF > /dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-new-c32
  namespace: $NS
  labels:
    id: api-new-c32
  annotations:
    kubernetes.io/change-cause: kubectl edit deployment api-new-c32 --namespace=aspen
spec:
  replicas: 3
  strategy:
    type: Recreate
  selector:
    matchLabels:
      id: api-new-c32
  template:
    metadata:
      labels:
        id: api-new-c32
        version: v5
    spec:
      containers:
      - name: nginx
        image: ngnix:1-alpine
        imagePullPolicy: IfNotPresent
        ports:
        - containerPort: 80
EOF
sleep 5

echo "Setup complete for Question 8: Deployment 'api-new-c32' with 5 revisions (revision 5 broken) ready in namespace 'aspen'"
exit 0
