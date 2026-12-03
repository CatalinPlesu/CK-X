#!/bin/bash

# Validate an ephemeral debug container named 'debugger' with a busybox image
# and targetContainerName pause was attached to pod shellless

if ! kubectl get pod shellless -n q16 > /dev/null 2>&1; then
    echo "Error: pod shellless does not exist in namespace q16"
    exit 1
fi

LIST=$(kubectl get pod shellless -n q16 -o jsonpath='{range .spec.ephemeralContainers[*]}{.name}|{.image}|{.targetContainerName}{"\n"}{end}' 2>/dev/null)

while IFS= read -r LINE; do
    [ -n "$LINE" ] || continue
    case "$LINE" in
        debugger\|*) ;;
        *) continue ;;
    esac
    IMAGE=$(printf '%s' "$LINE" | cut -d'|' -f2)
    TARGET=$(printf '%s' "$LINE" | cut -d'|' -f3)
    if printf '%s' "$IMAGE" | grep -q 'busybox' && [ "$TARGET" = "pause" ]; then
        echo "Success: ephemeral container 'debugger' (busybox, target pause) attached to shellless"
        exit 0
    fi
    echo "Error: ephemeral container 'debugger' exists but image='$IMAGE' target='$TARGET' (need busybox and targetContainerName pause)"
    exit 1
done <<EOF
$LIST
EOF

echo "Error: no ephemeral container named 'debugger' on shellless (kubectl debug shellless -n q16 --image=busybox:1.36 --target=pause -c debugger)"
exit 1
