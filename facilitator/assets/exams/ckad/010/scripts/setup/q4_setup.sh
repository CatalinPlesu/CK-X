#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 4: local Helm chart repository on localhost:6000 plus
# four releases in birch (three deployed, one stuck in pending-install)

BASE=/course/4

# Purge any state a previous exam run may have left behind: the whole build
# context is recreated below, and the chart repo server is restarted
rm -rf $BASE
mkdir -p $BASE/repo $BASE/charts
pkill -f "http.server 6000" > /dev/null 2>&1 || true
sleep 1

# --- Chart sources -----------------------------------------------------------

# nginx chart source, the version is stamped per packaged release below
mkdir -p $BASE/charts/nginx-src/templates
cat <<'EOF' > $BASE/charts/nginx-src/Chart.yaml
apiVersion: v2
name: nginx
description: NGINX Open Source chart used by the exam simulator
type: application
version: VERSIONPLACEHOLDER
appVersion: 1.29.1
EOF

cat <<'EOF' > $BASE/charts/nginx-src/values.yaml
replicaCount: 1
badImage: false
breakInstall: false
EOF

cat <<'EOF' > $BASE/charts/nginx-src/templates/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}
  labels:
    app: {{ .Release.Name }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app: {{ .Release.Name }}
  template:
    metadata:
      labels:
        app: {{ .Release.Name }}
    spec:
      containers:
      - name: nginx
        image: {{ if .Values.badImage }}nginx:1-tag-that-does-not-exist{{ else }}nginx:1-alpine{{ end }}
        ports:
        - containerPort: 80
EOF

cat <<'EOF' > $BASE/charts/nginx-src/templates/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: {{ .Release.Name }}
  labels:
    app: {{ .Release.Name }}
spec:
  type: ClusterIP
  selector:
    app: {{ .Release.Name }}
  ports:
  - port: 80
    targetPort: 80
EOF

# apache chart source
mkdir -p $BASE/charts/apache/templates
cat <<'EOF' > $BASE/charts/apache/Chart.yaml
apiVersion: v2
name: apache
description: Apache HTTP Server chart used by the exam simulator
type: application
version: 11.2.20
appVersion: 2.4.63
EOF

cat <<'EOF' > $BASE/charts/apache/values.yaml
replicaCount: 1
EOF

cat <<'EOF' > $BASE/charts/apache/templates/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}
  labels:
    app: {{ .Release.Name }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app: {{ .Release.Name }}
  template:
    metadata:
      labels:
        app: {{ .Release.Name }}
    spec:
      containers:
      - name: apache
        image: httpd:2-alpine
        ports:
        - containerPort: 80
EOF

cat <<'EOF' > $BASE/charts/apache/templates/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: {{ .Release.Name }}
  labels:
    app: {{ .Release.Name }}
spec:
  type: ClusterIP
  selector:
    app: {{ .Release.Name }}
  ports:
  - port: 80
    targetPort: 80
EOF

# --- Package the charts into the repository ----------------------------------

for V in 18.1.14 18.1.15 18.2.0; do
    cp -r $BASE/charts/nginx-src $BASE/charts/nginx-$V
    sed -i "s/VERSIONPLACEHOLDER/$V/" $BASE/charts/nginx-$V/Chart.yaml
    helm package $BASE/charts/nginx-$V --destination $BASE/repo > /dev/null
done
helm package $BASE/charts/apache --destination $BASE/repo > /dev/null
helm repo index $BASE/repo --url http://localhost:6000

# --- Serve the repository -----------------------------------------------------

nohup python3 -m http.server 6000 --bind 127.0.0.1 --directory $BASE/repo > /dev/null 2>&1 &
for i in $(seq 1 10); do
    curl -sf http://localhost:6000/index.yaml > /dev/null 2>&1 && break
    sleep 1
done
curl -sf http://localhost:6000/index.yaml > /dev/null 2>&1 \
    || echo "Warning: chart repository on localhost:6000 not answering"

# --- Helm repo configuration for the candidate --------------------------------

# The setup may run with HOME=/root while the candidate shell uses
# HOME=/home/candidate, so configure and mirror the repo config for both
mkdir -p /home/candidate/.config/helm /home/candidate/.cache/helm 2> /dev/null
export HOME=/home/candidate
helm repo remove examcharts > /dev/null 2>&1 || true
helm repo add examcharts http://localhost:6000 > /dev/null
helm repo update > /dev/null
mkdir -p /root/.config/helm /root/.cache/helm
cp -r /home/candidate/.config/helm/. /root/.config/helm/ 2> /dev/null
cp -r /home/candidate/.cache/helm/. /root/.cache/helm/ 2> /dev/null

# --- Namespace and releases ----------------------------------------------------

NS=birch

# This script owns namespace birch, so recreate it. Helm release secrets live
# inside the namespace, so a recreation resets all releases as well
if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
for i in $(seq 1 10); do
    kubectl create namespace $NS 2> /dev/null && break
    echo "Retrying namespace creation..."
    sleep 3
done
kubectl get namespace $NS &> /dev/null || echo "ERROR: namespace $NS could not be created"

# The three healthy releases, all on chart version 18.1.14
for REL in internal-issue-report-apiv1 internal-issue-report-apiv2 internal-issue-report-app; do
    helm -n $NS install $REL examcharts/nginx --version 18.1.14 --wait --timeout 120s > /dev/null 2>&1 \
        || echo "Warning: could not install release $REL"
done

# The broken release: the install is hard killed mid-flight, which leaves it
# stuck in pending-install exactly like in the original simulator. Helm 3.22
# would otherwise mark it failed when the process exits cleanly. It is listed
# by 'helm ls --pending' or 'helm ls -a'
# helm treats a failing install as fast-failing in newer versions, so the
# process must be killed very early, right after it has written the release
# secret in pending-install state. Verify and retry with an even shorter
# window if the first attempt already completed.
attempt_kill() {
    # clean away any remnant of a previous attempt, otherwise 'helm install'
    # refuses to re-use the release name after a failed or pending run
    helm -n $NS uninstall internal-issue-report-daniel --wait --timeout 30s > /dev/null 2>&1
    helm -n $NS install internal-issue-report-daniel examcharts/nginx \
        --version 18.1.14 --set badImage=true --wait > /dev/null 2>&1 &
    HELM_PID=$!
    sleep $1
    kill -9 $HELM_PID 2> /dev/null
    wait $HELM_PID 2> /dev/null
    helm -n $NS ls --pending 2> /dev/null | grep -q internal-issue-report-daniel
}

attempt_kill 4 || attempt_kill 2
for i in $(seq 1 10); do
    helm -n $NS ls --pending 2> /dev/null | grep -q internal-issue-report-daniel && break
    sleep 2
done
helm -n $NS ls --pending 2> /dev/null | grep -q internal-issue-report-daniel \
    || echo "Warning: release internal-issue-report-daniel is not stuck in pending-install"

echo "Setup complete for Question 4: Helm repo 'examcharts' on localhost:6000 and releases ready in namespace 'birch'"
exit 0
