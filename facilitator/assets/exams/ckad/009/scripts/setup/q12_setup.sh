#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 12: IngressClass traefik plus Deployments/Servations app1 and app2

NS=titan

# This script owns namespace titan (the Question 16 setup only ensures it exists),
# so recreate it to guarantee a clean, deterministic state
if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

# Existing IngressClass the candidate has to use, recreated so a previous
# run cannot leak modified definitions
kubectl delete ingressclass traefik --ignore-not-found=true --wait=true --timeout=30s 2> /dev/null
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: IngressClass
metadata:
  name: traefik
spec:
  controller: traefik.io/ingress-controller
EOF

# Content served by the two apps
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: app1-html
  namespace: titan
data:
  index.html: |
    hello from app1
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: app2-html
  namespace: titan
data:
  index.html: |
    hello from app2
EOF

# Backing deployments and services, app2 is exposed on port 8080
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app1
  namespace: titan
spec:
  replicas: 1
  selector:
    matchLabels:
      app: app1
  template:
    metadata:
      labels:
        app: app1
    spec:
      containers:
      - name: nginx
        image: nginx:1-alpine
        imagePullPolicy: IfNotPresent
        ports:
        - containerPort: 80
        volumeMounts:
        - name: html
          mountPath: /usr/share/nginx/html
      volumes:
      - name: html
        configMap:
          name: app1-html
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app2
  namespace: titan
spec:
  replicas: 1
  selector:
    matchLabels:
      app: app2
  template:
    metadata:
      labels:
        app: app2
    spec:
      containers:
      - name: nginx
        image: nginx:1-alpine
        imagePullPolicy: IfNotPresent
        ports:
        - containerPort: 80
        volumeMounts:
        - name: html
          mountPath: /usr/share/nginx/html
      volumes:
      - name: html
        configMap:
          name: app2-html
---
apiVersion: v1
kind: Service
metadata:
  name: app1
  namespace: titan
spec:
  type: ClusterIP
  selector:
    app: app1
  ports:
  - port: 80
    targetPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: app2
  namespace: titan
spec:
  type: ClusterIP
  selector:
    app: app2
  ports:
  - port: 8080
    targetPort: 80
EOF

echo "Setup complete for Question 12: IngressClass 'traefik' and apps 'app1' (80) / 'app2' (8080) ready in namespace 'titan'"
exit 0
