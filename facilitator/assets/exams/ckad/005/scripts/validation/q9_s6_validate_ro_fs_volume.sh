#!/bin/bash

# Validate readOnlyRootFilesystem true AND a writable emptyDir mounted at /tmp

ROFS=$(kubectl get pod galley-pod -n galley -o jsonpath='{.spec.containers[*].securityContext.readOnlyRootFilesystem}' 2>/dev/null)

# Collect the names of all emptyDir volumes
EMPTYDIRS=$(kubectl get pod galley-pod -n galley -o jsonpath='{.spec.volumes[?(@.emptyDir)].name}' 2>/dev/null)

MOUNT_OK=0
for VOL in $EMPTYDIRS; do
    MOUNTS=$(kubectl get pod galley-pod -n galley -o jsonpath="{.spec.containers[*].volumeMounts[?(@.name=='$VOL')].mountPath}" 2>/dev/null)
    for MOUNT in $MOUNTS; do
        if [ "$MOUNT" = "/tmp" ]; then
            MOUNT_OK=1
            break 2
        fi
    done
done

if [ "$ROFS" = "true" ] && [ "$MOUNT_OK" = "1" ]; then
    echo "Success: readOnlyRootFilesystem true with an emptyDir mounted at /tmp"
    exit 0
else
    echo "Error: readOnlyRootFilesystem='$ROFS', emptyDir mounted at /tmp found: $MOUNT_OK (expected true / 1)"
    exit 1
fi
