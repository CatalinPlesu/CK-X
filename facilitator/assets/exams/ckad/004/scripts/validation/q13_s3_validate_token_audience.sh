#!/bin/bash

# Validate the projected token with the required audience

AUD=$(kubectl get pod billet-pod -n billet -o jsonpath='{.spec.volumes[*].projected.sources[*].serviceAccountToken.audience}' 2>/dev/null)

if echo "$AUD" | grep -q 'billet-aud'; then
    echo "Success: projected token with audience billet-aud"
    exit 0
else
    echo "Error: no projected serviceAccountToken with audience billet-aud (got: '$AUD')"
    exit 1
fi
