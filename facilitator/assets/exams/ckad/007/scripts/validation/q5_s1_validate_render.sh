#!/bin/bash

# Validate Q5 check 1: kustomize renders, deployment.yaml is untouched,
# and the generated hash-suffixed names are present in the render

BASE_DEPLOY="/opt/course/5/deployment.yaml"
HASHES="/opt/course/5/.baseline-hashes"

if [ ! -f /opt/course/5/kustomization.yaml ]; then
    echo "Error: kustomization.yaml not found at /opt/course/5/kustomization.yaml"
    exit 1
fi

RENDER=$(kubectl kustomize /opt/course/5 2>/dev/null)
if [ $? -ne 0 ] || [ -z "$RENDER" ]; then
    echo "Error: kubectl kustomize /opt/course/5 fails - the kustomization.yaml is invalid, fix the render first"
    exit 1
fi

if [ ! -f "$BASE_DEPLOY" ]; then
    echo "Error: $BASE_DEPLOY is missing from /opt/course/5"
    exit 1
fi

if [ ! -f "$HASHES" ] || ! sha256sum -c "$HASHES" > /dev/null 2>&1; then
    echo "Error: deployment.yaml was modified - it must stay untouched (baseline hash mismatch)"
    exit 1
fi

if ! printf '%s\n' "$RENDER" | grep -Eq '^  name: web-config-[a-z0-9]+'; then
    echo "Error: render does not contain a generated ConfigMap name web-config-<hash> (configMapGenerator missing or disableNameSuffixHash set)"
    exit 1
fi

if ! printf '%s\n' "$RENDER" | grep -Eq '^  name: web-secret-[a-z0-9]+'; then
    echo "Error: render does not contain a generated Secret name web-secret-<hash> (secretGenerator missing or disableNameSuffixHash set)"
    exit 1
fi

echo "Success: kustomize renders, deployment.yaml is unchanged, and generated names web-config-<hash>/web-secret-<hash> are present"
exit 0
