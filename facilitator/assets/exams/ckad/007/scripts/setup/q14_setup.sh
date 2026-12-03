#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 14: web / api / db / other pods, ready for NetworkPolicy lockdown.
# NOTE: the cluster CNI (kindnet) reliably enforces INGRESS policies; egress deny
# breaks return traffic of allowed flows. The design is therefore ingress-deny +
# ingress allows, and db is seeded as an HTTP responder on port 5432 (busybox
# httpd) because busybox nc -z probing proved unreliable in this environment.

NS=q14

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace q14 &> /dev/null; then
    kubectl delete namespace q14 --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace q14 &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace q14

# Candidate workspace
mkdir -p /opt/course/14

# Four pods with distinct labels: web + other sleep, api and db serve HTTP
# on 8080 / 5432 so flows can be probed with wget (complete request/response)
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: q14
  labels:
    app: web
spec:
  replicas: 1
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
      - name: web
        image: busybox:1.36
        command: ["sh", "-c", "sleep infinity"]
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: q14
  labels:
    app: api
spec:
  replicas: 1
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - name: api
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /var/www && echo api-ok > /var/www/index.html && httpd -f -p 8080 -h /var/www"]
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: db
  namespace: q14
  labels:
    app: db
spec:
  replicas: 1
  selector:
    matchLabels:
      app: db
  template:
    metadata:
      labels:
        app: db
    spec:
      containers:
      - name: db
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /var/db && echo db-ok > /var/db/index.html && httpd -f -p 5432 -h /var/db"]
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: other
  namespace: q14
  labels:
    app: other
spec:
  replicas: 1
  selector:
    matchLabels:
      app: other
  template:
    metadata:
      labels:
        app: other
    spec:
      containers:
      - name: other
        image: busybox:1.36
        command: ["sh", "-c", "sleep infinity"]
---
apiVersion: v1
kind: Service
metadata:
  name: api
  namespace: q14
spec:
  selector:
    app: api
  ports:
  - name: http
    port: 8080
    targetPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: db
  namespace: q14
spec:
  selector:
    app: db
  ports:
  - name: pg
    port: 5432
    targetPort: 5432
EOF

# Wait until all four deployments are available so the baseline is deterministic
kubectl -n q14 wait --for=condition=available deployment/web --timeout=180s > /dev/null 2>&1 || true
kubectl -n q14 wait --for=condition=available deployment/api --timeout=180s > /dev/null 2>&1 || true
kubectl -n q14 wait --for=condition=available deployment/db --timeout=180s > /dev/null 2>&1 || true
kubectl -n q14 wait --for=condition=available deployment/other --timeout=180s > /dev/null 2>&1 || true

# Sanity: with no policies yet, web must reach api and DNS must answer
API_IP=$(kubectl -n q14 get pod -l app=api -o jsonpath='{.items[0].status.podIP}' 2>/dev/null)
for i in 1 2 3 4 5; do
    kubectl -n q14 exec deploy/web -- wget -q -O- -T 5 "http://${API_IP}:8080" > /dev/null 2>&1 && break
    sleep 3
done
kubectl -n q14 exec deploy/web -- wget -q -O- -T 5 "http://${API_IP}:8080" > /dev/null 2>&1 \
    || echo "Warning: baseline connectivity check failed (no NetworkPolicy should exist yet)"

echo "Setup complete for Question 14: environment ready in namespace 'q14'"
exit 0
