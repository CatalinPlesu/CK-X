#!/bin/bash

# Validate the projected token decodes to a JWT with aud containing vault.

TOKEN=$(kubectl exec tokens -n q10 -- cat /var/run/secrets/vault/vault-token 2> /dev/null)
if [ -z "$TOKEN" ]; then
    echo "Error: no token readable at /var/run/secrets/vault/vault-token inside pod tokens"
    exit 1
fi

PAYLOAD=$(printf '%s' "$TOKEN" | cut -d. -f2 2> /dev/null)
B64=$(printf '%s' "$PAYLOAD" | tr -- '-_' '+/')
case $(( ${#B64} % 4 )) in
    2) B64="${B64}==" ;;
    3) B64="${B64}="  ;;
esac
DECODED=$(printf '%s\n' "$B64" | base64 -d 2> /dev/null)

if ! printf '%s' "$DECODED" | grep -q '"aud"'; then
    DECODED=$(kubectl exec tokens -n q10 -- sh -c "cut -d. -f2 /var/run/secrets/vault/vault-token | tr '-_' '+/' | base64 -d 2>/dev/null" 2> /dev/null || true)
fi

if ! printf '%s' "$DECODED" | grep -q '"aud"'; then
    echo "Error: could not decode the projected token as a JWT"
    exit 1
fi

if ! printf '%s' "$DECODED" | grep -q '"aud":\["vault"\]'; then
    echo "Error: the token audience is not vault (decoded payload: $(printf '%s' "$DECODED" | grep -o '"aud":[^,]*' | head -1))"
    exit 1
fi

echo "Success: projected token carries audience vault"
exit 0
