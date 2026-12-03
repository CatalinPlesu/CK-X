#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 4: empty workspace - the candidate builds, lints, packages and installs their own chart

NS=q04

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace q04 &> /dev/null; then
    kubectl delete namespace q04 --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace q04 &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace q04

# Bring the local chart repository up as well (nginx:1.25 is pullable from Docker Hub,
# so nothing needs pre-loading on the node - this only keeps the environment uniform)
source "$(dirname "$0")/00_shared_charts.sh"
ckx_chart_repo_up

# Candidate workspace: the chart source lives here, packages land in out/
rm -rf /opt/course/4
mkdir -p /opt/course/4 /opt/course/4/out

# Task note
cat <<'EOF' > /opt/course/4/task.txt
Q4 - Create, lint, package and install your own chart (namespace q04)

- cd /opt/course/4 && helm create notes
- notes/Chart.yaml: version 0.3.0, appVersion "2.0"
- notes/values.yaml: replicaCount 2, greeting hello, image.tag pinned to "1.25"
- Add notes/templates/notes-config.yaml creating a ConfigMap named
  {{ .Release.Name }}-notes with key greeting from {{ .Values.greeting | quote }}
- helm lint, then helm package into /opt/course/4/out
- helm install notes /opt/course/4/out/notes-0.3.0.tgz -n q04 --set greeting=howdy
EOF

echo "Setup complete for Question 4: environment ready in namespace 'q04'"
exit 0
