#!/bin/bash
# Check that the image was pushed to the local registry with the correct tag.
# The manifest itself is fetched, so a dangling registry tag (deleted image,
# tag still listed until garbage collection) cannot falsely pass.

REGISTRY=http://localhost:5000
REPO=sun-cipher
TAG=v1
ACCEPT='Accept: application/vnd.docker.distribution.manifest.v2+json, application/vnd.docker.distribution.manifest.list.v2+json, application/vnd.oci.image.manifest.v1+json, application/vnd.oci.image.index.v1+json'

HTTP_CODE=$(curl -s -o /dev/null -w '%{http_code}' -H "$ACCEPT" \
    --max-time 10 "$REGISTRY/v2/$REPO/manifests/$TAG" 2> /dev/null)

if [ "$HTTP_CODE" = "200" ]; then
  echo "✅ Image '$REPO' with tag '$TAG' available in the registry"
  exit 0
else
  echo "❌ Image '$REPO' with tag '$TAG' not found in the registry at $REGISTRY (http status: ${HTTP_CODE:-none})"
  exit 1
fi
