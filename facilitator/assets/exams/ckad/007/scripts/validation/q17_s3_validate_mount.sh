#!/bin/bash

# Validate pod tokens mounts a projected volume at /var/run/secrets/vault whose
# serviceAccountToken source has path vault-token and expirationSeconds 3600

if ! kubectl get pod tokens -n q17 > /dev/null 2>&1; then
    echo "Error: pod 'tokens' does not exist in namespace q17 (the mount check depends on it)"
    exit 1
fi

# Find a projected volume with path vault-token and expirationSeconds 3600
POD_JSONPATH='{range .spec.volumes[*]}{.name}|{.projected.sources[*].serviceAccountToken.path}|{.projected.sources[*].serviceAccountToken.expirationSeconds}{"\n"}{end}'
VOLUME=""
while IFS= read -r LINE; do
    [ -n "$LINE" ] || continue
    case "$LINE" in
        *\|vault-token\|3600*) VOLUME=${LINE%%|*}; break ;;
    esac
done <<EOF
$(kubectl get pod tokens -n q17 -o jsonpath="$POD_JSONPATH" 2>/dev/null)
EOF

if [ -z "$VOLUME" ]; then
    echo "Error: no projected serviceAccountToken source with path vault-token and expirationSeconds 3600 found on pod tokens"
    exit 1
fi

MOUNT=$(kubectl get pod tokens -n q17 -o jsonpath="{.spec.containers[?(@.name=='main')].volumeMounts[?(@.name=='$VOLUME')].mountPath}" 2>/dev/null)
if [ "$MOUNT" != "/var/run/secrets/vault" ]; then
    echo "Error: projected volume '$VOLUME' is mounted at '$MOUNT' on container main (expected /var/run/secrets/vault)"
    exit 1
fi

echo "Success: container main mounts the projected vault-token volume (expirationSeconds 3600) at /var/run/secrets/vault"
exit 0
