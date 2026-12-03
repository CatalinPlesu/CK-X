#!/bin/bash

# Validate that a configMapGenerator-produced ConfigMap (app-config-<hash>)
# exists in rigging and carries mode=rigging

MATCHED=$(kubectl get configmap -n rigging -o name 2>/dev/null | grep -E '^configmap/(app-config|config)' | head -n 1)

if [ -z "$MATCHED" ]; then
    echo "Error: no generated ConfigMap app-config-<hash> found in namespace rigging"
    exit 1
fi

DATA=$(kubectl get "$MATCHED" -n rigging -o json 2>/dev/null)

if echo "$DATA" | grep -q '"mode":"rigging"' || echo "$DATA" | grep -q 'mode=rigging'; then
    echo "Success: $MATCHED exists in rigging and carries mode=rigging"
    exit 0
else
    echo "Error: ConfigMap $MATCHED exists but does not contain mode=rigging"
    exit 1
fi
