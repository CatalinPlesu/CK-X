#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 2: release shop seeded with 4 revisions, currently deployed on a BROKEN rollback

NS=q02

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace q02 &> /dev/null; then
    kubectl delete namespace q02 --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace q02 &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace q02

# Build webchart 0.1.0 / 0.2.0 + shop 1.0.0 and serve them at http://localhost:8879
source "$(dirname "$0")/00_shared_charts.sh"
ckx_chart_repo_up

# The setup installs from the local repository itself
helm repo remove exam > /dev/null 2>&1 || true
helm repo add exam http://localhost:8879 > /dev/null 2>&1 \
    || echo "Warning: could not add helm repo exam"

# Revision 1: healthy nginx:1.25
helm install shop exam/shop --version 1.0.0 -n q02 --set image.tag=1.25 > /dev/null 2>&1 \
    || echo "Warning: could not install revision 1 of shop"
kubectl -n q02 wait --for=condition=available deployment/shop-shop --timeout=180s > /dev/null 2>&1 || true

# Revision 2: healthy nginx:1.26 - the NEWEST HEALTHY revision the candidate must find
helm upgrade shop exam/shop --version 1.0.0 -n q02 --set image.tag=1.26 > /dev/null 2>&1 \
    || echo "Warning: could not upgrade to revision 2 of shop"
kubectl -n q02 wait --for=condition=available deployment/shop-shop --timeout=180s > /dev/null 2>&1 || true

# Revision 3: BROKEN - an image tag that can never be pulled
helm upgrade shop exam/shop --version 1.0.0 -n q02 --set image.tag=1.26-nope > /dev/null 2>&1 \
    || echo "Warning: could not upgrade to revision 3 of shop"

# Revision 4: someone rolled back ONTO the broken revision - the bad rollback already happened
helm rollback shop 3 -n q02 > /dev/null 2>&1 \
    || echo "Warning: could not roll back to revision 3 of shop"

# Wait until the broken state is clearly visible (no fixed sleep, small retry loop)
for i in $(seq 1 10); do
    BROKEN=$(kubectl get pods -n q02 -l app=shop-shop \
        -o jsonpath='{range .items[*]}{.status.containerStatuses[*].state.waiting.reason}{"\n"}{end}' 2>/dev/null \
        | grep -Ec 'ImagePullBackOff|ErrImagePull')
    [ "${BROKEN:-0}" -ge 1 ] 2>/dev/null && break
    sleep 3
done

# Candidate workspace
rm -rf /opt/course/2
mkdir -p /opt/course/2/out

# Task note
cat <<'EOF' > /opt/course/2/task.txt
Q2 - Roll back to the last healthy revision (namespace q02)

The release shop was upgraded onto an unpullable image tag, and a rollback was
then made ONTO that broken revision, so the newest history entry is broken too.

- Inspect helm history shop -n q02 and helm get values shop -n q02 --revision <N>
- Find the NEWEST revision whose image tag is actually healthy
- helm rollback shop <N> -n q02
- Save ONLY the number of that revision to /opt/course/2/out/q02-revision.txt
- Do NOT reinstall the release - the history must stay intact
EOF

echo "Setup complete for Question 2: environment ready in namespace 'q02'"
exit 0
