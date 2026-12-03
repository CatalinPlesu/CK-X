#!/bin/bash
exec >> /proc/1/fd/1 2>&1


# Log function with timestamp
log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

# Set defaults
NUMBER_OF_NODES=${1:-1}
EXAM_ID=${2:-""}

export KUBECONFIG=/home/candidate/.kube/kubeconfig
STATE_DIR=/tmp/ckx-exam-state

echo "Exam ID: $EXAM_ID"
echo "Number of nodes: $NUMBER_OF_NODES"

#check docker is running
if ! docker info > /dev/null 2>&1; then
  log "Docker is not running"
  log "Attempting to start docker"
  dockerd &
  sleep 5
  #check docker is running 3 times with 5 second interval
  for i in {1..3}; do
    if docker info > /dev/null 2>&1; then
      log "Docker started successfully"
      break
    fi
    log "Docker failed to start, retrying..."
    sleep 5
  done
fi

log "Starting exam environment preparation with $NUMBER_OF_NODES node(s)"

# Validate input
if ! [[ "$NUMBER_OF_NODES" =~ ^[0-9]+$ ]]; then
  log "ERROR: Number of nodes must be a positive integer"
  exit 1
fi

# CK-X normally creates a nested k3d cluster at this point. This deployment
# uses the host's existing minikube cluster instead. The kubeconfig is
# generated on the host by scripts/setup-minikube-kubeconfig.sh and mounted
# read-only by docker compose.
if [ ! -f "$KUBECONFIG" ]; then
  log "ERROR: kubeconfig not found at $KUBECONFIG"
  log "Run ./scripts/setup-minikube-kubeconfig.sh on the host, then restart the stack."
  exit 1
fi

log "Using shared minikube cluster from $KUBECONFIG"

#Pull assets from URL
curl facilitator:3000/api/v1/exams/$EXAM_ID/assets -o assets.tar.gz

mkdir -p /tmp/exam-assets
#Unzip assets
tar -xzvf assets.tar.gz -C /tmp/exam-assets

#Remove assets.tar.gz
rm assets.tar.gz

#make every file in /tmp/exam-assets executable
find /tmp/exam-assets -type f -exec chmod +x {} \;

echo "Exam assets downloaded and prepared successfully"

#wait till api-server is ready
attempt=0
until kubectl get nodes > /dev/null 2>&1; do
  attempt=$((attempt+1))
  if [ "$attempt" -ge 60 ]; then
    log "ERROR: Kubernetes API server is not reachable after 5 minutes"
    kubectl get nodes || true
    exit 1
  fi
  log "API server is not ready, retrying..."
  sleep 5
done

echo "API server is ready"

# Record the namespaces that exist before the lab is installed, so cleanup can
# remove only what the lab created and leave pre-existing namespaces alone.
# Only Active namespaces are recorded: a namespace that is mid-deletion
# (Terminating) from a previous cleanup can be resurrected by a setup script
# while this prepare runs, and listing it here would hide the recreation from
# the diff below, making cleanup skip it forever.
rm -rf "$STATE_DIR"
mkdir -p "$STATE_DIR"
kubectl get namespaces --field-selector=status.phase=Active -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' | sort > "$STATE_DIR/namespaces-before.txt"

#Run setup scripts. Every setup script runs with `set -e`, so a failed
# kubectl call aborts it before it can claim success. A failing script is
# reported and retried once after wedged namespaces were force-finalized,
# instead of the whole bootstrap pretending everything worked.
SETUP_FAILURES=0
FAILED_SCRIPTS=""
for script in /tmp/exam-assets/scripts/setup/q*_setup.sh; do
  [ -e "$script" ] || continue
  rc=0
  $script || rc=$?
  if [ "$rc" -ne 0 ]; then
    log "SETUP FAILED: $script (exit $rc)"
    SETUP_FAILURES=$((SETUP_FAILURES+1))
    FAILED_SCRIPTS="$FAILED_SCRIPTS $script"
  fi
done

# Namespace deletion on the shared minikube cluster occasionally never
# completes (a finalizer wedge leaves the namespace Terminating forever), and
# every recreate attempt then fails with "namespace ... is being terminated".
# Force-complete those finalizations, then give the failed setup scripts
# exactly one retry before reporting failure.
force_finalize_terminating_namespaces() {
  kubectl get namespaces --field-selector=status.phase=Terminating -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' 2>/dev/null | while read -r ns; do
    [ -z "$ns" ] && continue
    kubectl get namespace "$ns" -o json 2>/dev/null | python3 -c '
import json, sys
n = json.load(sys.stdin)
n["spec"]["finalizers"] = []
print(json.dumps(n))' 2>/dev/null | kubectl replace --raw "/api/v1/namespaces/$ns/finalize" -f - > /dev/null 2>&1 \
      && log "Force-finalized stuck namespace '$ns'" \
      || log "WARNING: could not force-finalize namespace '$ns'"
  done
}

if [ "$SETUP_FAILURES" -gt 0 ]; then
  log "Force-finalizing wedged namespaces and retrying $SETUP_FAILURES failed setup script(s)"
  force_finalize_terminating_namespaces
  for script in $FAILED_SCRIPTS; do
    if $script; then
      SETUP_FAILURES=$((SETUP_FAILURES-1))
      log "Retry succeeded: $script"
    else
      log "SETUP STILL FAILING after retry: $script"
    fi
  done
fi

# Post-setup verification: an exam can ship verify_setup.sh next to its setup
# scripts to assert the initial state every task text promises (existing
# resources, clean slates, task files). It catches a setup script that
# "succeeded" without producing the promised state.
VERIFY_FAILURES=0
VERIFY_SCRIPT=/tmp/exam-assets/scripts/setup/verify_setup.sh
if [ -f "$VERIFY_SCRIPT" ]; then
  log "Running post-setup verification of the promised initial state"
  if ! bash "$VERIFY_SCRIPT"; then
    VERIFY_FAILURES=1
    log "POST-SETUP VERIFICATION FAILED: the environment does not match the tasks' promised initial state"
  else
    log "Post-setup verification passed"
  fi
fi

kubectl get namespaces -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' | sort > "$STATE_DIR/namespaces-after.txt"
comm -13 "$STATE_DIR/namespaces-before.txt" "$STATE_DIR/namespaces-after.txt" > "$STATE_DIR/created-namespaces.txt"

if [ "$SETUP_FAILURES" -gt 0 ] || [ "$VERIFY_FAILURES" -gt 0 ]; then
  log "Exam environment preparation finished with $SETUP_FAILURES failed setup script(s) and verification status $([ "$VERIFY_FAILURES" -gt 0 ] && echo FAILED || echo OK)"
  exit 1
fi

log "Exam environment preparation completed successfully"
exit 0
