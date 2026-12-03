#!/bin/bash

# Validate token lifetime is 3600 seconds and the path is vault-token.

TOKEN=$(kubectl exec tokens -n q10 -- cat /var/run/secrets/vault/vault-token 2> /dev/null)
PAYLOAD=$(printf '%s' "$TOKEN" | cut -d. -f2 2> /dev/null)
B64=$(printf '%s' "$PAYLOAD" | tr -- '-_' '+/')
case $(( ${#B64} % 4 )) in
    2) B64="${B64}==" ;;
    3) B64="${B64}="  ;;
esac
DECODED=$(printf '%s\n' "$B64" | base64 -d 2> /dev/null)
if ! printf '%s' "$DECODED" | grep -q '"exp"'; then
    DECODED=$(kubectl exec tokens -n q10 -- sh -c "cut -d. -f2 /var/run/secrets/vault/vault-token | tr '-_' '+/' | base64 -d 2>/dev/null" 2> /dev/null || true)
fi

EXP=$(printf '%s' "$DECODED" | grep -o '"exp":[0-9]*' | grep -o '[0-9]*' | head -1)
IAT=$(printf '%s' "$DECODED" | grep -o '"iat":[0-9]*' | grep -o '[0-9]*' | head -1)
LIFETIME=""
if [ -n "$EXP" ] && [ -n "$IAT" ]; then
    LIFETIME=$((EXP - IAT))
fi

if [ "$LIFETIME" != "3600" ]; then
    echo "Error: token lifetime is '$LIFETIME', expected 3600 (expirationSeconds: 3600)"
    exit 1
fi

echo "Success: token lifetime is exactly 3600 seconds at /var/run/secrets/vault/vault-token"
exit 0
