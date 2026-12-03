#!/usr/bin/env bash
#
# Generate .kube/minikube-kubeconfig from the host's running minikube profile.
#
# CK-X normally ships its own nested k3d cluster. This deployment replaces that
# cluster with an existing minikube instance. The jumphost container consumes
# the generated kubeconfig via a read-only bind mount, and reaches the API
# server through the "minikube" docker bridge network.
#
# Usage:
#   ./scripts/setup-minikube-kubeconfig.sh
#   MINIKUBE_PROFILE=myprofile ./scripts/setup-minikube-kubeconfig.sh
#
# Re-run this whenever minikube is recreated (the node IP and/or client
# certificates change).

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE="${MINIKUBE_PROFILE:-minikube}"
OUT_DIR="${ROOT_DIR}/.kube"
OUT_FILE="${OUT_DIR}/minikube-kubeconfig"
API_PORT="8443"

log() { printf '%s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

command -v minikube >/dev/null 2>&1 || die "minikube is not installed"
command -v kubectl >/dev/null 2>&1 || die "kubectl is not installed"

if ! minikube status -p "$PROFILE" >/dev/null 2>&1; then
  die "minikube profile '${PROFILE}' is not running (start it with: minikube start -p ${PROFILE})"
fi

NODE_IP="$(minikube ip -p "$PROFILE")"
[ -n "$NODE_IP" ] || die "could not determine the node IP for profile '${PROFILE}'"

mkdir -p "$OUT_DIR"
umask 077

# --flatten embeds the CA and client certificate/key so the file is
# self-contained and does not depend on ~/.minikube inside the container.
kubectl config view --raw --flatten --minify --context "$PROFILE" > "$OUT_FILE"

CLUSTER_NAME="$(kubectl --kubeconfig "$OUT_FILE" config view -o jsonpath='{.clusters[0].name}')"
[ -n "$CLUSTER_NAME" ] || die "generated kubeconfig does not contain a cluster"

# The host kubeconfig points at 127.0.0.1:<random-port>, which is unreachable
# from containers. Address the API server on the minikube bridge network.
kubectl --kubeconfig "$OUT_FILE" config set-cluster "$CLUSTER_NAME" \
  --server="https://${NODE_IP}:${API_PORT}" >/dev/null

chmod 600 "$OUT_FILE"

log "Wrote ${OUT_FILE}"
log "  cluster: ${CLUSTER_NAME}"
log "  server:  https://${NODE_IP}:${API_PORT}"

if command -v curl >/dev/null 2>&1; then
  if curl -sk --connect-timeout 5 "https://${NODE_IP}:${API_PORT}/version" >/dev/null; then
    log "  status:  reachable"
  else
    log "warning: https://${NODE_IP}:${API_PORT}/version is not reachable from the host"
    log "         (the jumphost reaches it over the docker 'minikube' network, which may still work)"
  fi
fi
