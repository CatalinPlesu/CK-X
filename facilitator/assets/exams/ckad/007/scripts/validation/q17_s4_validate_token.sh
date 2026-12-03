#!/bin/bash

# Validate the mounted vault token decodes to a JWT whose payload has audience
# 'vault' and exp - iat == 3600. Decode on the jumphost first (005 q11_s3
# approach), with in-pod busybox fallbacks for padding edge cases.

NS=q17
POD=tokens
TOKEN_PATH="/var/run/secrets/vault/vault-token"

if ! kubectl get pod $POD -n $NS > /dev/null 2>&1; then
    echo "Error: pod $POD does not exist in namespace q17 (the token check depends on it)"
    exit 1
fi

TOKEN=$(kubectl exec $POD -n $NS -- cat "$TOKEN_PATH" 2>/dev/null)
if [ -z "$TOKEN" ]; then
    echo "Error: no token readable at $TOKEN_PATH inside pod tokens"
    exit 1
fi

DECODED=""
if command -v base64 > /dev/null 2>&1; then
    PAYLOAD=$(printf '%s' "$TOKEN" | cut -d. -f2 2>/dev/null)
    B64=$(printf '%s' "$PAYLOAD" | tr -- '-_' '+/')
    case $(( ${#B64} % 4 )) in
        2) B64="${B64}==" ;;
        3) B64="${B64}="  ;;
    esac
    DECODED=$(printf '%s\n' "$B64" | base64 -d 2>/dev/null)
fi

if ! printf '%s' "$DECODED" | grep -q '"aud"'; then
    DECODED=$(kubectl exec $POD -n $NS -- sh -c "cut -d. -f2 '$TOKEN_PATH' | tr '-_' '+/' | base64 -d 2>/dev/null" 2>/dev/null || true)
fi
if ! printf '%s' "$DECODED" | grep -q '"aud"'; then
    DECODED=$(kubectl exec $POD -n $NS -- sh -c "cut -d. -f2 '$TOKEN_PATH' | tr '-_' '+/' | sed 's/\$/==/' | base64 -d 2>/dev/null" 2>/dev/null || true)
fi

AUD_OK=0
printf '%s' "$DECODED" | grep -q '"aud"' && printf '%s' "$DECODED" | grep -q 'vault' && AUD_OK=1

EXP=$(printf '%s' "$DECODED" | grep -o '"exp":[0-9]*' | grep -o '[0-9]*' | head -1)
IAT=$(printf '%s' "$DECODED" | grep -o '"iat":[0-9]*' | grep -o '[0-9]*' | head -1)
LIFETIME=""
if [ -n "$EXP" ] && [ -n "$IAT" ]; then
    LIFETIME=$((EXP - IAT))
fi

if [ "$AUD_OK" = "1" ] && [ "$LIFETIME" = "3600" ]; then
    echo "Success: token payload has audience vault and exp - iat = 3600"
    exit 0
else
    echo "Error: token payload audience-ok=$AUD_OK lifetime='$LIFETIME' (expected audience vault and 3600) - check audience and expirationSeconds in the projected volume"
    exit 1
fi
