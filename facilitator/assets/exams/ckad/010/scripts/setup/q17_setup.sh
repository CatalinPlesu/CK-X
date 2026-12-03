#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 17: Kustomize canary setups in tea-one and tea-two

# This script owns both namespaces, so recreate them. Deployments from a
# previous exam run (wrong replica counts) must never survive.
for NS in tea-one tea-two; do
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
done

# Purge the whole Kustomize tree, it is rebuilt below
rm -rf /course/17
mkdir -p /course/17/tea-one /course/17/tea-two/base /course/17/tea-two/prod

# --- tea-one: a pure bundler, replica counts live in the Deployment files -----

cat <<'EOF' > /course/17/tea-one/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - deployment-current.yaml
  - deployment-canary.yaml
  - service.yaml
EOF

cat <<'EOF' > /course/17/tea-one/deployment-current.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: current
  namespace: tea-one
  labels:
    app: tea-one
spec:
  replicas: 3
  selector:
    matchLabels:
      app: tea-one
      version: current
  template:
    metadata:
      labels:
        app: tea-one
        version: current
    spec:
      containers:
      - name: web
        image: nginx:1-alpine
        command: ["sh", "-c", "echo $HOSTNAME > /usr/share/nginx/html/index.html && exec nginx -g 'daemon off;'"]
        ports:
        - containerPort: 80
EOF

cat <<'EOF' > /course/17/tea-one/deployment-canary.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: canary
  namespace: tea-one
  labels:
    app: tea-one
spec:
  replicas: 1
  selector:
    matchLabels:
      app: tea-one
      version: canary
  template:
    metadata:
      labels:
        app: tea-one
        version: canary
    spec:
      containers:
      - name: web
        image: nginx:1-alpine
        command: ["sh", "-c", "echo $HOSTNAME > /usr/share/nginx/html/index.html && exec nginx -g 'daemon off;'"]
        ports:
        - containerPort: 80
EOF

cat <<'EOF' > /course/17/tea-one/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: tea-one
  namespace: tea-one
spec:
  type: NodePort
  selector:
    app: tea-one
  ports:
  - port: 80
    nodePort: 30020
EOF

# --- tea-two: base plus prod overlay, replica counts live in the overlay ------

cat <<'EOF' > /course/17/tea-two/base/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - deployment-current.yaml
  - deployment-canary.yaml
  - service.yaml
EOF

cat <<'EOF' > /course/17/tea-two/base/deployment-current.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: current
  namespace: tea-two
  labels:
    app: tea-two
spec:
  replicas: 1
  selector:
    matchLabels:
      app: tea-two
      version: current
  template:
    metadata:
      labels:
        app: tea-two
        version: current
    spec:
      containers:
      - name: web
        image: nginx:1-alpine
        command: ["sh", "-c", "echo $HOSTNAME > /usr/share/nginx/html/index.html && exec nginx -g 'daemon off;'"]
        ports:
        - containerPort: 80
EOF

cat <<'EOF' > /course/17/tea-two/base/deployment-canary.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: canary
  namespace: tea-two
  labels:
    app: tea-two
spec:
  replicas: 1
  selector:
    matchLabels:
      app: tea-two
      version: canary
  template:
    metadata:
      labels:
        app: tea-two
        version: canary
    spec:
      containers:
      - name: web
        image: nginx:1-alpine
        command: ["sh", "-c", "echo $HOSTNAME > /usr/share/nginx/html/index.html && exec nginx -g 'daemon off;'"]
        ports:
        - containerPort: 80
EOF

cat <<'EOF' > /course/17/tea-two/base/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: tea-two
  namespace: tea-two
spec:
  type: NodePort
  selector:
    app: tea-two
  ports:
  - port: 80
    nodePort: 30030
EOF

cat <<'EOF' > /course/17/tea-two/prod/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - ../base
replicas:
  - name: current
    count: 10
  - name: canary
    count: 0
EOF

# --- Apply the initial live state ---------------------------------------------

kubectl apply -k /course/17/tea-one > /dev/null
kubectl apply -k /course/17/tea-two/prod > /dev/null
kubectl -n tea-one rollout status deployment/current --timeout=180s > /dev/null 2>&1
kubectl -n tea-two rollout status deployment/current --timeout=180s > /dev/null 2>&1

# --- Host aliases so the Services are reachable as one.tea.local/two.tea.local -

NODEIP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
if grep -q 'one.tea.local' /etc/hosts 2> /dev/null; then
    sed -i "s/^.*one.tea.local.*$/$NODEIP one.tea.local two.tea.local/" /etc/hosts
else
    echo "$NODEIP one.tea.local two.tea.local" >> /etc/hosts
fi

echo "Setup complete for Question 17: Kustomize trees in /course/17 applied, tea-one (3/1) and tea-two prod (10/0) ready"
exit 0
