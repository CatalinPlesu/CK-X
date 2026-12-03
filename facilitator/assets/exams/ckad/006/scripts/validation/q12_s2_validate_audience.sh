#!/bin/bash

# Validate a projected volume carries a serviceAccountToken with audience my-api-audience

AUD=$(kubectl get pod api-client -n projtoken -o jsonpath='{.spec.volumes[*].projected.sources[*].serviceAccountToken.audience}' 2>/dev/null)

if echo "$AUD" | grep -qw 'my-api-audience'; then
    echo "Success: projected serviceAccountToken with audience my-api-audience"
    exit 0
else
    echo "Error: no projected serviceAccountToken with audience 'my-api-audience' (got: '$AUD')"
    exit 1
fi
