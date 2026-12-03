#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 3: repair a fat, broken single-stage Dockerfile

NS=smelt

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace smelt &> /dev/null; then
    kubectl delete namespace smelt --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace smelt &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace smelt

# Candidate workspace with a deliberately bad Dockerfile
mkdir -p /opt/course/3
cat <<'EOF' > /opt/course/3/main.go
package main

import "fmt"

func main() {
	fmt.Println("forge-cli operational")
}
EOF
cat <<'EOF' > /opt/course/3/go.mod
module forge-cli

go 1.21
EOF
cat <<'EOF' > /opt/course/3/Dockerfile
FROM golang:1.21
WORKDIR /src
COPY main.go go.mod ./
RUN go build -o forge-cli .
CMD ["./forge-cli"]
EOF

echo "Setup complete for Question 3: broken Dockerfile in /opt/course/3"
exit 0
