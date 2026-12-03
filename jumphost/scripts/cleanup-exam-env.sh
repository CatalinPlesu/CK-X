#!/bin/bash
exec >> /proc/1/fd/1 2>&1

# cleanup-exam-env.sh
#
# This script cleans up the exam environment on the jumphost.
# CK-X normally deletes its own nested k3d cluster here. This deployment runs
# labs against a shared minikube cluster, so only the namespaces created by the
# lab are removed; minikube itself is left running.
#
# Usage: cleanup-exam-env.sh
#
# Example: cleanup-exam-env.sh

export KUBECONFIG=/home/candidate/.kube/kubeconfig
STATE_DIR=/tmp/ckx-exam-state

# Log function with timestamp
log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

log "Starting exam environment cleanup"

if [ -f "$STATE_DIR/created-namespaces.txt" ] && [ -f "$KUBECONFIG" ]; then
  while IFS= read -r ns; do
    [ -n "$ns" ] || continue
    case "$ns" in
      default|kube-system|kube-public|kube-node-lease)
        log "Skipping protected namespace $ns"
        continue
        ;;
    esac
    log "Deleting namespace created by the lab: $ns"
    kubectl delete namespace "$ns" --ignore-not-found=true --wait=false
  done < "$STATE_DIR/created-namespaces.txt"
  # Namespace deletion on the shared minikube cluster occasionally never
  # completes: the namespace stays Terminating forever and the next exam's
  # bootstrap then fails to recreate it ("... is being terminated" retry
  # loops). Force-complete the finalization of anything still stuck so the
  # wedge cannot leak into the next exam run.
  sleep 10
  kubectl get namespaces --field-selector=status.phase=Terminating -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' 2>/dev/null | while read -r ns; do
    [ -n "$ns" ] || continue
    if kubectl get namespace "$ns" -o json 2>/dev/null | python3 -c '
import json, sys
n = json.load(sys.stdin)
n["spec"]["finalizers"] = []
print(json.dumps(n))' 2>/dev/null | kubectl replace --raw "/api/v1/namespaces/$ns/finalize" -f - > /dev/null 2>&1; then
      log "Force-finalized stuck namespace '$ns'"
    else
      log "WARNING: could not force-finalize namespace '$ns'"
    fi
  done
else
  log "No namespace snapshot found; skipping namespace cleanup"
fi

#cleanup docker env (the jumphost's own docker daemon only)
log "Cleaning up docker environment"
docker rm -f ckx-registry > /dev/null 2>&1 || true
# Remove the candidate's container and the lab-specific images. A full image
# prune stays skipped on purpose (see comment above), but these two images
# must not leak into the next exam run where q11's validation checks for
# exactly them. Removing two named images is cheap even on the vfs driver.
docker rm -f sun-cipher > /dev/null 2>&1 || true
docker image rm -f localhost:5000/sun-cipher:v1 sun-static:v1 > /dev/null 2>&1 || true
# Only dangling volumes and networks are pruned here. Image and build-cache
# prunes were removed on purpose: under the vfs storage driver they walk every
# layer on disk and take minutes, and keeping the images makes the next exam
# start faster (the candidate's docker builds reuse the cached layers). Run
# `docker system prune -a --volumes` by hand between exams if disk fills up.
docker volume prune -f > /dev/null 2>&1 || true
docker network prune -f > /dev/null 2>&1 || true

# Lab ckad-010 (Exam 10) leftovers
# Question 4 leaves a nohup'd chart repository server on port 6000 and the
# 'examcharts' repository configured for both the candidate's and root's helm
# config. Question 17 appends tea.local host aliases to /etc/hosts. None of
# these live inside a namespace, so they must be cleaned explicitly to keep
# the next exam run free of stale state
pkill -f "http.server 6000" > /dev/null 2>&1 || true
for h in /home/candidate /root; do
  HOME=$h helm repo remove examcharts > /dev/null 2>&1 || true
done
sed -i '/tea\.local/d' /etc/hosts 2> /dev/null || true

# Remove the exam environment directory
log "Removing exam environment directory"
rm -rf /tmp/exam-env
rm -rf /tmp/exam
# Remove candidate task files so every lab run starts from a clean slate
rm -rf /opt/course
rm -rf /course

# Remove the exam assets directory
log "Removing exam assets directory"
rm -rf /tmp/exam-assets
rm -rf "$STATE_DIR"

log "Exam environment cleanup completed successfully"
exit 0
