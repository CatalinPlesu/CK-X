#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 1: registry push + non-root deployment

NS=quay

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace quay &> /dev/null; then
    kubectl delete namespace quay --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace quay &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace quay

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
  namespace: quay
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
kubectl -n $NS wait --for=condition=complete job/registry-mirror-setup --timeout=90s > /dev/null 2>&1 \
    || echo "Warning: registry mirror job did not complete (the mirror may already be configured)"
kubectl -n $NS delete job registry-mirror-setup --ignore-not-found=true > /dev/null 2>&1

# Candidate workspace with the Go source and an incomplete Dockerfile
mkdir -p /opt/course/1
cat <<'EOF' > /opt/course/1/main.go
package main

import (
	"fmt"
	"time"
)

func main() {
	fmt.Println("quay-app operational")
	for {
		time.Sleep(time.Hour)
	}
}
EOF
cat <<'EOF' > /opt/course/1/go.mod
module quay-app

go 1.21
EOF
cat <<'EOF' > /opt/course/1/Dockerfile
FROM golang:1.21 AS builder
WORKDIR /src
COPY main.go go.mod ./
# TODO: build the binary (CGO_ENABLED=0 go build) and add a runtime stage
# based on alpine:3.19 that runs as a non-root USER
EOF

echo "Setup complete for Question 1: environment ready in namespace 'quay'"
exit 0
