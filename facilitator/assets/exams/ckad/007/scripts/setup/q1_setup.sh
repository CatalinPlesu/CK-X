#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 1: install webchart 0.1.0 from the local repo as release blog (values file + --set overrides)

NS=q01

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace q01 &> /dev/null; then
    kubectl delete namespace q01 --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace q01 &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace q01

# Build webchart 0.1.0 / 0.2.0 + shop 1.0.0 and serve them at http://localhost:8879
source "$(dirname "$0")/00_shared_charts.sh"
ckx_chart_repo_up

# Candidate workspace
rm -rf /opt/course/1
mkdir -p /opt/course/1/out

# Task note
cat <<'EOF' > /opt/course/1/task.txt
Q1 - Install a chart from the local chart repository (namespace q01)

- Add the repository: helm repo add exam http://localhost:8879
- Write /opt/course/1/blog-values.yaml with replicaCount: 2 and service.port: 8080
- Install chart webchart version 0.1.0 from the exam repo as release blog in q01,
  using that values file, plus --set image.tag=1.26 and --set-string message=007
  (the message must stay the exact STRING 007 - a plain --set message=007 would
  coerce it to the number 7)
- Wait for the rollout to complete
EOF

echo "Setup complete for Question 1: environment ready in namespace 'q01'"
exit 0
