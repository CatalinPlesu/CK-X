#!/bin/bash

# Validate the mounted token decodes to a JWT whose payload carries audience my-api-audience

NS=projtoken
POD=api-client
AUD=my-api-audience

if ! kubectl get pod $POD -n $NS &> /dev/null; then
    echo "Error: pod api-client does not exist in namespace projtoken"
    exit 1
fi

# Enumerate every projected serviceAccountToken source: "volumeName|tokenPath"
VOL_INFO=$(kubectl get pod $POD -n $NS -o jsonpath='{range .spec.volumes[*]}{.name}|{.projected.sources[*].serviceAccountToken.path}{"\n"}{end}' 2>/dev/null)

FOUND=0
while IFS= read -r LINE; do
    # skip volumes without a serviceAccountToken source (line is "volumeName|")
    case "$LINE" in
        *"|"*) ;;
        *) continue ;;
    esac
    VOLNAME=${LINE%%|*}
    TOKENPATH=${LINE#*|}
    [ -n "$TOKENPATH" ] || continue

    # resolve every container mount of this volume into a full token file path
    MOUNTS=$(kubectl get pod $POD -n $NS -o jsonpath="{.spec.containers[*].volumeMounts[?(@.name=='$VOLNAME')].mountPath}" 2>/dev/null)
    for MOUNT in $MOUNTS; do
        CAND="$MOUNT/$TOKENPATH"
        TOKEN=$(kubectl exec $POD -n $NS -- cat "$CAND" 2>/dev/null) || continue
        [ -n "$TOKEN" ] || continue

        # preferred: decode the JWT payload (middle segment, base64url) on the jumphost
        DECODED=""
        if command -v base64 &> /dev/null; then
            PAYLOAD=$(printf '%s' "$TOKEN" | cut -d. -f2 2>/dev/null)
            B64=$(printf '%s' "$PAYLOAD" | tr -- '-_' '+/')
            case $(( ${#B64} % 4 )) in
                2) B64="${B64}==" ;;
                3) B64="${B64}="  ;;
            esac
            DECODED=$(printf '%s\n' "$B64" | base64 -d 2>/dev/null)
        fi

        # fallback: decode inside the busybox container (with and without padding)
        if ! printf '%s' "$DECODED" | grep -q "\"$AUD\""; then
            DECODED=$(kubectl exec $POD -n $NS -- sh -c "cut -d. -f2 '$CAND' | tr '\-_' '\+/' | base64 -d 2>/dev/null" 2>/dev/null || true)
        fi
        if ! printf '%s' "$DECODED" | grep -q "\"$AUD\""; then
            DECODED=$(kubectl exec $POD -n $NS -- sh -c "cut -d. -f2 '$CAND' | tr '\-_' '\+/' | sed 's/\$/==/' | base64 -d 2>/dev/null" 2>/dev/null || true)
        fi

        if printf '%s' "$DECODED" | grep -q "\"$AUD\""; then
            FOUND=1
            break 2
        fi
    done
done <<EOF
$VOL_INFO
EOF

if [ "$FOUND" = "1" ]; then
    echo "Success: mounted token decodes with audience $AUD"
    exit 0
else
    echo "Error: no mounted token in api-client decodes with audience '$AUD'"
    exit 1
fi
