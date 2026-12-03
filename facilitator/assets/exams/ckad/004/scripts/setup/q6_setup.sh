#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 6: bake an ARG as ENV, verify through a Job

NS=kiln

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace kiln &> /dev/null; then
    kubectl delete namespace kiln --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace kiln &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace kiln

mkdir -p /opt/course/6
cat <<'EOF' > /opt/course/6/main.go
package main

import (
	"fmt"
	"os"
)

func main() {
	fmt.Printf("APP_VERSION=%s\n", os.Getenv("APP_VERSION"))
}
EOF
cat <<'EOF' > /opt/course/6/go.mod
module forge-report

go 1.21
EOF
cat <<'EOF' > /opt/course/6/Dockerfile
FROM golang:1.21 AS builder
WORKDIR /src
COPY main.go go.mod ./
# TODO: build the binary, then add a runtime stage that declares
# ARG APP_VERSION=v1.7 and bakes it into the image as ENV APP_VERSION
EOF

echo "Setup complete for Question 6: workspace ready in /opt/course/6, namespace 'kiln'"
exit 0
