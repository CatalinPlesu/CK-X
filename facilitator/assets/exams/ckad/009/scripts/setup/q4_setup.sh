#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 4: blue-green deployments web-blue/web-green and Service web-svc

NS=venus

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

# Content served by the two versions
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: web-blue-html
  namespace: venus
data:
  index.html: |
    here is web-blue
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: web-green-html
  namespace: venus
data:
  index.html: |
    here is web-green
EOF

# Blue runs version blue, green runs version green - both on nginx:1.30-alpine.
# The candidate updates web-green to nginx:1.31-alpine.
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-blue
  namespace: venus
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web
      version: blue
  template:
    metadata:
      labels:
        app: web
        version: blue
    spec:
      containers:
      - name: nginx
        image: nginx:1.30-alpine
        ports:
        - containerPort: 80
        volumeMounts:
        - name: html
          mountPath: /usr/share/nginx/html
      volumes:
      - name: html
        configMap:
          name: web-blue-html
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-green
  namespace: venus
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web
      version: green
  template:
    metadata:
      labels:
        app: web
        version: green
    spec:
      containers:
      - name: nginx
        image: nginx:1.30-alpine
        ports:
        - containerPort: 80
        volumeMounts:
        - name: html
          mountPath: /usr/share/nginx/html
      volumes:
      - name: html
        configMap:
          name: web-green-html
---
apiVersion: v1
kind: Service
metadata:
  name: web-svc
  namespace: venus
spec:
  type: ClusterIP
  selector:
    app: web
  ports:
  - name: "80"
    port: 80
    targetPort: 80
EOF

echo "Setup complete for Question 4: deployments 'web-blue' and 'web-green' with Service 'web-svc' ready in namespace 'venus'"
exit 0
