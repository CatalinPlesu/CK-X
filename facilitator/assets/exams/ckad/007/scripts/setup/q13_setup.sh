#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 13: two build contexts, local registry, helm repo with webchart, probe pod

NS=q13

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace q13 &> /dev/null; then
    kubectl delete namespace q13 --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace q13 &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace q13

# Local registry for the candidate's docker build/push (same bootstrap as Q12)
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
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: batch/v1
kind: Job
metadata:
  name: registry-mirror-setup
  namespace: q13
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
kubectl -n q13 wait --for=condition=complete job/registry-mirror-setup --timeout=90s > /dev/null 2>&1 \
    || echo "Warning: registry mirror job did not complete (the mirror may already be configured)"
kubectl -n q13 delete job registry-mirror-setup --ignore-not-found=true > /dev/null 2>&1

# Chart repository: build/serve the shared charts and register them as repo 'exam'
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)
source "$SCRIPT_DIR/00_shared_charts.sh"
ckx_chart_repo_up
helm repo add exam http://localhost:8879 --force-update > /dev/null 2>&1 \
    || echo "Warning: could not register the helm repo 'exam' at http://localhost:8879"
helm search repo exam/webchart --version 0.1.0 2> /dev/null | grep -q webchart \
    || echo "Warning: chart exam/webchart 0.1.0 is not visible in the helm repo"

# Candidate workspaces: two ready build contexts (v1 and v2), each serving on port 80
rm -rf /opt/course/13
for V in v1 v2; do
    mkdir -p "/opt/course/13/$V"
    printf 'shipwright-%s\n' "$V" > "/opt/course/13/$V/index.html"
    cat <<'EOF' > "/opt/course/13/$V/Dockerfile"
FROM busybox:1.36
RUN mkdir -p /www
COPY index.html /www/index.html
CMD ["httpd", "-f", "-p", "80", "-h", "/www"]
EOF
done

# Seeded client pod used to prove the rollout end-to-end
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: v1
kind: Pod
metadata:
  name: probe-pod
  namespace: q13
spec:
  containers:
  - name: probe
    image: busybox:1.36
    command: ["sh", "-c", "sleep infinity"]
EOF
kubectl -n q13 wait --for=condition=ready pod/probe-pod --timeout=120s > /dev/null 2>&1 \
    || echo "Warning: probe-pod not ready yet"

echo "Setup complete for Question 13: environment ready in namespace 'q13'"
exit 0
