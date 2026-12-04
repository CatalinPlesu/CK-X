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

# Namespace deletion on the shared minikube cluster occasionally never
# completes: the namespace stays Terminating forever and recreating it then
# fails with "... is being terminated" retry loops. Force-complete the
# finalization of anything stuck, before and after the churn this script does.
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

# Track a failing step without aborting the whole preparation, so one broken
# question cannot hide the state of the others.
SETUP_FAILURES=0
FAILED_STEPS=""
run_step() {
  local name="$1"; shift
  rc=0
  "$@" || rc=$?
  if [ "$rc" -ne 0 ]; then
    log "SETUP FAILED: $name (exit $rc)"
    SETUP_FAILURES=$((SETUP_FAILURES+1))
    FAILED_STEPS="$FAILED_STEPS$name\n"
  fi
}

# Namespace names declared by the exam's 00-namespaces.yaml. The file format
# is fixed by convention (apiVersion/kind/metadata/name per doc), so a tiny
# parser is enough and no yaml lib is needed.
exam_namespaces() {
  python3 - "$1" <<'PYEOF'
import re, sys
text = open(sys.argv[1]).read()
for m in re.finditer(r"kind: Namespace\nmetadata:\s*\n\s*name:\s*([A-Za-z0-9-]+)", text):
    print(m.group(1))
PYEOF
}

prepare_from_manifests() {
  log "Manifest-based exam detected"

  # 1. Fresh task files: reset /course and copy the shipped tree in.
  rm -rf /course
  mkdir -p /course
  if [ -d /tmp/exam-assets/taskfiles ]; then
    cp -a /tmp/exam-assets/taskfiles/. /course/
    log "Task files copied to /course"
  fi

  # 2. Wipe the exam's namespaces once, then make sure none of them stays
  #    wedged in Terminating. This replaces the per-script delete/recreate
  #    cycles that used to trigger the chronic finalization wedge.
  local ns_file=/tmp/exam-assets/manifests/00-namespaces.yaml
  local exam_ns
  exam_ns=$(exam_namespaces "$ns_file")
  if [ -z "$exam_ns" ]; then
    log "ERROR: no Namespace documents found in $ns_file"
    SETUP_FAILURES=$((SETUP_FAILURES+1))
    return 1
  fi
  for ns in $exam_ns; do
    kubectl delete namespace "$ns" --ignore-not-found=true --wait=false > /dev/null 2>&1 || true
  done
  local waited=0
  while [ "$waited" -lt 90 ]; do
    pending=""
    for ns in $exam_ns; do
      [ "$(kubectl get namespace "$ns" -o jsonpath='{.status.phase}' 2>/dev/null)" = "Terminating" ] && pending="$pending $ns"
    done
    [ -z "$pending" ] && break
    force_finalize_terminating_namespaces
    sleep 5
    waited=$((waited+5))
  done

  # 3. Recreate the namespaces and wait until they are Active.
  if ! kubectl apply -f "$ns_file" > /dev/null; then
    log "SETUP FAILED: applying $ns_file"
    SETUP_FAILURES=$((SETUP_FAILURES+1))
    return 1
  fi
  for ns in $exam_ns; do
    kubectl wait --for=jsonpath='{.status.phase}'=Active namespace/"$ns" --timeout=60s > /dev/null 2>&1 \
      || { log "SETUP FAILED: namespace $ns not Active in time"; SETUP_FAILURES=$((SETUP_FAILURES+1)); }
  done

  # 4. Pre hooks: leftovers the namespace wipe cannot reach (shared default
  #    namespace, cluster-scoped PVs).
  for hook in /tmp/exam-assets/hooks/pre/*.sh; do
    [ -e "$hook" ] || continue
    run_step "$(basename "$hook")" bash "$hook"
  done

  # 5. Validate every manifest against the live API before mutating anything:
  #    a broken exam must fail here, not halfway through the apply.
  for mf in /tmp/exam-assets/manifests/q*.yaml; do
    [ -e "$mf" ] || continue
    run_step "dry-run $(basename "$mf")" kubectl apply --dry-run=server -f "$mf"
  done
  if [ "$SETUP_FAILURES" -gt 0 ]; then
    log "Aborting before apply: manifest validation failed"
    return 1
  fi

  # 6. Apply the exam manifests.
  for mf in /tmp/exam-assets/manifests/q*.yaml; do
    [ -e "$mf" ] || continue
    run_step "apply $(basename "$mf")" kubectl apply -f "$mf"
  done

  # 7. Post hooks: everything that genuinely needs code (helm repository for
  #    q4, kustomize apply for q17).
  for hook in /tmp/exam-assets/hooks/post/*.sh; do
    [ -e "$hook" ] || continue
    run_step "$(basename "$hook")" bash "$hook"
  done
}

prepare_from_scripts() {
  log "Script-based exam detected"

  force_finalize_terminating_namespaces

  #Run setup scripts. Every setup script runs with `set -e`, so a failed
  # kubectl call aborts it before it can claim success. A failing script is
  # reported and retried once after wedged namespaces were force-finalized,
  # instead of the whole bootstrap pretending everything worked.
  for script in /tmp/exam-assets/scripts/setup/q*_setup.sh; do
    [ -e "$script" ] || continue
    run_step "$script" bash "$script"
  done

  if [ "$SETUP_FAILURES" -gt 0 ]; then
    log "Force-finalizing wedged namespaces and retrying $SETUP_FAILURES failed setup script(s)"
    force_finalize_terminating_namespaces
    for script in $FAILED_STEPS; do
      [ -e "$script" ] || continue
      rc=0
      bash "$script" || rc=$?
      if [ "$rc" -eq 0 ]; then
        SETUP_FAILURES=$((SETUP_FAILURES-1))
        FAILED_STEPS=$(printf "%b" "$FAILED_STEPS" | grep -v "^$script\$" || true)
        log "Retry succeeded: $script"
      else
        log "SETUP STILL FAILING after retry: $script"
      fi
    done
  fi
}

if [ -d /tmp/exam-assets/manifests ]; then
  prepare_from_manifests
  if [ "$SETUP_FAILURES" -gt 0 ]; then
    # The wipe is asynchronous; a stale object from the previous session can
    # still be visible to the first dry-run while its namespace is being torn
    # down. Everything above is idempotent, so settle and retry exactly once.
    log "Settling 15s and retrying the manifest preparation once"
    sleep 15
    force_finalize_terminating_namespaces
    SETUP_FAILURES=0
    FAILED_STEPS=""
    prepare_from_manifests
  fi
else
  prepare_from_scripts
fi

# Post-setup verification: an exam can ship verify_setup.sh to assert the
# initial state every task text promises (existing resources, clean slates,
# task files). It catches a setup that "succeeded" without producing the
# promised state.
VERIFY_FAILURES=0
VERIFY_SCRIPT=/tmp/exam-assets/scripts/setup/verify_setup.sh
[ -f "$VERIFY_SCRIPT" ] || VERIFY_SCRIPT=/tmp/exam-assets/verify_setup.sh
if [ -f "$VERIFY_SCRIPT" ]; then
  log "Running post-setup verification of the promised initial state"
  if ! bash "$VERIFY_SCRIPT"; then
    # A freshly (re)created cluster is still pulling images while verification
    # runs; give the cluster one settle window and verify again before
    # declaring the environment broken.
    log "Verification had failures - settling 45s and re-verifying once"
    sleep 45
    force_finalize_terminating_namespaces
    if bash "$VERIFY_SCRIPT"; then
      VERIFY_FAILURES=0
      log "Post-setup verification passed on re-run"
    else
      VERIFY_FAILURES=1
      log "POST-SETUP VERIFICATION FAILED: the environment does not match the tasks' promised initial state"
    fi
  else
    log "Post-setup verification passed"
  fi
fi

kubectl get namespaces -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' | sort > "$STATE_DIR/namespaces-after.txt"
comm -13 "$STATE_DIR/namespaces-before.txt" "$STATE_DIR/namespaces-after.txt" > "$STATE_DIR/created-namespaces.txt"

if [ "$SETUP_FAILURES" -gt 0 ] || [ "$VERIFY_FAILURES" -gt 0 ]; then
  log "Exam environment preparation finished with $SETUP_FAILURES failed step(s) and verification status $([ "$VERIFY_FAILURES" -gt 0 ] && echo FAILED || echo OK)"
  exit 1
fi

log "Exam environment preparation completed successfully"
exit 0
