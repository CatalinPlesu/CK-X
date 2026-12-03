#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 15: Deployment web-moon mounting a ConfigMap that does not exist yet

NS=moon

# moon is owned by the Question 13 setup, only make sure it exists
if ! kubectl get namespace $NS &> /dev/null; then
    kubectl create namespace $NS
fi

# Remove leftovers from previous runs so the pods really wait for the ConfigMap
kubectl -n $NS delete deployment web-moon --ignore-not-found=true > /dev/null 2>&1
kubectl -n $NS delete configmap configmap-web-moon-html --ignore-not-found=true > /dev/null 2>&1

kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-moon
  namespace: $NS
spec:
  replicas: 5
  selector:
    matchLabels:
      app: web-moon
  template:
    metadata:
      labels:
        app: web-moon
    spec:
      containers:
      - name: nginx
        image: nginx:1-alpine
        imagePullPolicy: IfNotPresent
        ports:
        - containerPort: 80
        volumeMounts:
        - name: html-volume
          mountPath: /usr/share/nginx/html
      volumes:
      - name: html-volume
        configMap:
          name: configmap-web-moon-html
EOF

# Content the candidate packs into the ConfigMap under key index.html
mkdir -p /course/15
cat <<'EOF' > /course/15/web-moon.html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Web Moon Webpage</title>
</head>
<body>
This is some great content.
</body>
</html>
EOF

echo "Setup complete for Question 15: Deployment 'web-moon' and /course/15/web-moon.html ready in namespace 'moon'"
exit 0
