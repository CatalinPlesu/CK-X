#!/bin/bash

# Validate the image config blob sets a non-root User (neither empty, 0 nor root).
# Docker 29 pushes an OCI index (manifest list with an attestation entry), so the
# manifest walk is: index -> amd64/linux image manifest -> config digest -> blob.

ACCEPT_ALL='application/vnd.docker.distribution.manifest.v2+json, application/vnd.docker.distribution.manifest.list.v2+json, application/vnd.oci.image.manifest.v1+json, application/vnd.oci.image.index.v1+json'
MANIFEST=$(curl -s --max-time 10 -H "Accept: $ACCEPT_ALL" localhost:5000/v2/q12/app/manifests/v1 2>/dev/null)

# If the response is an index, resolve the amd64/linux image manifest first
if printf '%s' "$MANIFEST" | grep -q '"manifests"'; then
    DIGEST=$(printf '%s' "$MANIFEST" | grep -B4 '"architecture": "amd64"' | grep -o 'sha256:[a-f0-9]*' | head -1)
    if [ -z "$DIGEST" ]; then
        echo "Error: OCI index has no amd64/linux entry for q12/app:v1"
        exit 1
    fi
    MANIFEST=$(curl -s --max-time 10 -H 'Accept: application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json' "localhost:5000/v2/q12/app/manifests/$DIGEST" 2>/dev/null)
fi

CONFIG_DIGEST=$(printf '%s' "$MANIFEST" | sed 's/.*"config"//' | grep -o 'sha256:[a-f0-9]*' | head -1)
if [ -z "$CONFIG_DIGEST" ]; then
    echo "Error: could not read the config digest from the q12/app:v1 manifest"
    exit 1
fi

CONFIG=$(curl -s --max-time 10 "localhost:5000/v2/q12/app/blobs/$CONFIG_DIGEST" 2>/dev/null)
USER_FIELD=$(printf '%s' "$CONFIG" | grep -o '"User": *"[^"]*"' | head -1 | sed 's/.*"User": *//' | tr -d '"')
RUN_USER=$(printf '%s' "$USER_FIELD" | cut -d: -f1)

if [ -z "$RUN_USER" ]; then
    echo "Error: image config User is empty (image runs as root) - add a USER directive to the final stage"
    exit 1
fi
if [ "$RUN_USER" = "0" ] || [ "$RUN_USER" = "root" ] || [ "$RUN_USER" = "00" ]; then
    echo "Error: image config User is '$USER_FIELD' (root) - expected a non-root uid like 10001"
    exit 1
fi

echo "Success: image runs as non-root user '$USER_FIELD'"
exit 0
