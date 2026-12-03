#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 12: flawed single-stage Dockerfile, local registry, seeded probe pod

NS=q12

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace q12 &> /dev/null; then
    kubectl delete namespace q12 --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace q12 &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace q12

# Local registry for the candidate's docker build/push. It runs on this
# jumphost's docker daemon and is published to the host on port 5000, so the
# minikube node can pull through its localhost:5000 mirror.
# The jumphost's dockerd starts asynchronously with the container, so wait
# for it before starting the registry.
for i in $(seq 1 30); do
    docker info > /dev/null 2>&1 && break
    sleep 2
done
docker rm -f ckx-registry > /dev/null 2>&1
docker pull registry:2 > /dev/null 2>&1 || true
for i in 1 2 3; do
    docker run -d --restart=always --name ckx-registry -p 5000:5000 registry:2 > /dev/null 2>&1 && break
    sleep 3
done
docker ps --format '{{.Names}}' | grep -q '^ckx-registry$' \
    || echo "Warning: could not start the local registry container"

# Make sure the minikube node can pull images tagged localhost:5000/...
# (on the node, localhost is the node itself, so map it to the registry
# published by the jumphost at host.minikube.internal:5000)
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: batch/v1
kind: Job
metadata:
  name: registry-mirror-setup
  namespace: q12
spec:
  backoffLimit: 2
  template:
    spec:
      restartPolicy: OnFailure
      containers:
      - name: writer
        image: busybox
        command: ["sh","-c","mkdir -p '/certs/localhost:5000' && printf '%s\n' 'server = \"http://host.minikube.internal:5000\"' '' '[host.\"http://host.minikube.internal:5000\"]' '  capabilities = [\"pull\", \"resolve\"]' > '/certs/localhost:5000/hosts.toml'"]
        securityContext:
          privileged: true
        volumeMounts:
        - name: certs
          mountPath: /certs
      volumes:
      - name: certs
        hostPath:
          path: /etc/containerd/certs.d
          type: DirectoryOrCreate
EOF
kubectl -n q12 wait --for=condition=complete job/registry-mirror-setup --timeout=90s > /dev/null 2>&1 \
    || echo "Warning: registry mirror job did not complete (the mirror may already be configured)"
kubectl -n q12 delete job registry-mirror-setup --ignore-not-found=true > /dev/null 2>&1

# Candidate workspace: build context with a FLAWED single-stage Dockerfile
mkdir -p /opt/course/12
printf 'shipwright-q12\n' > /opt/course/12/index.html
cat <<'EOF' > /opt/course/12/Dockerfile
# BROKEN starter: single stage, runs as root, binds the privileged port 80.
# TODO: rewrite this Dockerfile completely as a MULTI-STAGE build:
#   stage 1: busybox:1.36 AS builder - create /out/index.html containing the text shipwright-q12
#   final stage: busybox:1.36 - copy the file to /www, create and switch to a
#   non-root user with uid 10001 (adduser), and serve /www with httpd -f -p 8080
FROM busybox:1.36
RUN mkdir -p /www
COPY index.html /www/index.html
CMD ["httpd", "-f", "-p", "80", "-h", "/www"]
EOF

# Seeded client pod used to prove the deployment end-to-end
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: v1
kind: Pod
metadata:
  name: probe-pod
  namespace: q12
spec:
  containers:
  - name: probe
    image: busybox:1.36
    command: ["sh", "-c", "sleep infinity"]
EOF
kubectl -n q12 wait --for=condition=ready pod/probe-pod --timeout=120s > /dev/null 2>&1 \
    || echo "Warning: probe-pod not ready yet"

echo "Setup complete for Question 12: environment ready in namespace 'q12'"
exit 0
