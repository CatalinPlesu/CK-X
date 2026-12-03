#!/bin/bash

# Validate Q8 check 1: base/all.yaml exists, is valid multi-doc YAML, and
# renders Deployment legacy-webchart (2 replicas, nginx:1.25) + Service port 8080

FILE="/opt/course/8/base/all.yaml"

if [ ! -s "$FILE" ]; then
    echo "Error: $FILE not found or empty - run the helm template command from the task first"
    exit 1
fi

# YAML parse gate: kustomize only succeeds over valid multi-doc YAML
TMPDIR_PARSE=$(mktemp -d)
cp "$FILE" "$TMPDIR_PARSE/all.yaml"
printf 'resources:\n  - all.yaml\n' > "$TMPDIR_PARSE/kustomization.yaml"
if ! kubectl kustomize "$TMPDIR_PARSE" > /dev/null 2>&1; then
    rm -rf "$TMPDIR_PARSE"
    echo "Error: base/all.yaml is not valid YAML - kustomize cannot parse it (is the full helm template output redirected into the file?)"
    exit 1
fi
rm -rf "$TMPDIR_PARSE"

DEPLOY_DOC=$(awk '/^kind: Deployment/{f=1} f&&/^---$/{exit} f' "$FILE")
SERVICE_DOC=$(awk '/^kind: Service/{f=1} f&&/^---$/{exit} f' "$FILE")

if [ -z "$DEPLOY_DOC" ]; then
    echo "Error: base/all.yaml contains no Deployment document"
    exit 1
fi

if ! printf '%s\n' "$DEPLOY_DOC" | grep -q 'name: legacy-webchart'; then
    echo "Error: the rendered Deployment is not named legacy-webchart (helm template release name must be 'legacy')"
    exit 1
fi

if ! printf '%s\n' "$DEPLOY_DOC" | grep -q 'replicas: 2'; then
    echo "Error: the rendered Deployment does not have replicas: 2 (use --set replicaCount=2)"
    exit 1
fi

if ! printf '%s\n' "$DEPLOY_DOC" | grep -q 'nginx:1.25'; then
    echo "Error: the rendered Deployment does not use nginx:1.25 - chart version must be 0.1.0 (--version 0.1.0)"
    exit 1
fi

if ! printf '%s\n' "$SERVICE_DOC" | grep -q 'port: 8080'; then
    echo "Error: the rendered Service does not expose port 8080 (use --set service.port=8080)"
    exit 1
fi

echo "Success: base/all.yaml is valid YAML with Deployment legacy-webchart (2 replicas, nginx:1.25) and Service port 8080"
exit 0
