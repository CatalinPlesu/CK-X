#!/bin/bash

# Validate Q5 check 2: the rendered Deployment references the generated
# hash-suffixed ConfigMap (envFrom) and Secret (volume at /etc/web)

RENDER=$(kubectl kustomize /opt/course/5 2>/dev/null) || {
    echo "Error: kubectl kustomize /opt/course/5 fails - fix the render before checking the rewritten references"
    exit 1
}

CM_NAME=$(printf '%s\n' "$RENDER" | grep -E '^  name: web-config-[a-z0-9]+' | head -1 | awk '{print $2}')
SECRET_NAME=$(printf '%s\n' "$RENDER" | grep -E '^  name: web-secret-[a-z0-9]+' | head -1 | awk '{print $2}')

if [ -z "$CM_NAME" ]; then
    echo "Error: no generated ConfigMap web-config-<hash> found in the render (configMapGenerator missing)"
    exit 1
fi

if [ -z "$SECRET_NAME" ]; then
    echo "Error: no generated Secret web-secret-<hash> found in the render (secretGenerator missing)"
    exit 1
fi

DEPLOY_DOC=$(printf '%s\n' "$RENDER" | awk '/^kind: Deployment/{f=1} f&&/^---$/{exit} f')

if [ -z "$DEPLOY_DOC" ]; then
    echo "Error: no Deployment found in the kustomize render"
    exit 1
fi

if ! printf '%s\n' "$DEPLOY_DOC" | grep -A2 'configMapRef:' | grep -q "name: $CM_NAME"; then
    echo "Error: the rendered Deployment envFrom still references '$(printf '%s\n' "$DEPLOY_DOC" | grep -A2 'configMapRef:' | grep 'name:' | awk '{print $2}')' instead of the generated '$CM_NAME'"
    exit 1
fi

if ! printf '%s\n' "$DEPLOY_DOC" | grep -q "secretName: $SECRET_NAME"; then
    echo "Error: the rendered Deployment volume still references '$(printf '%s\n' "$DEPLOY_DOC" | grep 'secretName:' | awk '{print $2}')' instead of the generated '$SECRET_NAME'"
    exit 1
fi

if ! printf '%s\n' "$DEPLOY_DOC" | grep -q 'mountPath: /etc/web'; then
    echo "Error: the rendered Deployment no longer mounts the secret volume at /etc/web"
    exit 1
fi

echo "Success: rendered Deployment references $CM_NAME via envFrom and mounts $SECRET_NAME at /etc/web"
exit 0
