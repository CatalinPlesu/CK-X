#!/bin/bash

# Validate the configmap shares the projected volume

CM=$(kubectl get pod billet-pod -n billet -o jsonpath='{.spec.volumes[*].projected.sources[*].configMap.name}' 2>/dev/null)

if echo "$CM" | grep -q 'billet-cfg'; then
    echo "Success: billet-cfg is projected into the pod"
    exit 0
else
    echo "Error: billet-cfg not part of a projected volume (got: '$CM')"
    exit 1
fi
