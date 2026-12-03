#!/bin/bash

# Validate the pushed image: repo q12/app lists tag v1 AND the manifest resolves
# via the registry HTTP API (docker v2 and OCI media types both accepted)

TAGS=$(curl -s --max-time 10 localhost:5000/v2/q12/app/tags/list 2>/dev/null)
if ! printf '%s' "$TAGS" | grep -q '"v1"'; then
    echo "Error: registry repo q12/app has no tag v1 (tags: $TAGS) - was 'docker push localhost:5000/q12/app:v1' run?"
    exit 1
fi

ACCEPT='application/vnd.docker.distribution.manifest.v2+json, application/vnd.docker.distribution.manifest.list.v2+json, application/vnd.oci.image.manifest.v1+json, application/vnd.oci.image.index.v1+json'
MANIFEST=$(curl -s --max-time 10 -H "Accept: $ACCEPT" localhost:5000/v2/q12/app/manifests/v1 2>/dev/null)
if ! printf '%s' "$MANIFEST" | grep -q 'schemaVersion'; then
    echo "Error: manifest for localhost:5000/q12/app:v1 does not resolve from the registry API"
    exit 1
fi

echo "Success: registry lists tag v1 for q12/app and the manifest resolves"
exit 0
