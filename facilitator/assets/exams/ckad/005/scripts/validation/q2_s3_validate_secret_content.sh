#!/bin/bash

# Validate that the generated Secret decodes to password=rigpass

MATCHED=$(kubectl get secret -n rigging -o name 2>/dev/null | grep -E '^secret/(app-creds|creds)' | head -n 1)

if [ -z "$MATCHED" ]; then
    echo "Error: no generated Secret app-creds-<hash> found in namespace rigging"
    exit 1
fi

# secretGenerator literals style: key 'password' holds rigpass
PASSWORD=$(kubectl get "$MATCHED" -n rigging -o jsonpath='{.data.password}' 2>/dev/null)
if [ -n "$PASSWORD" ] && [ "$(echo "$PASSWORD" | base64 -d 2>/dev/null)" = "rigpass" ]; then
    echo "Success: $MATCHED decodes to password=rigpass"
    exit 0
fi

# secretGenerator files style: key 'creds.txt' holds "password=rigpass"
CREDS=$(kubectl get "$MATCHED" -n rigging -o jsonpath='{.data.creds\.txt}' 2>/dev/null)
if [ -n "$CREDS" ] && echo "$CREDS" | base64 -d 2>/dev/null | grep -q 'password=rigpass'; then
    echo "Success: $MATCHED decodes to password=rigpass"
    exit 0
fi

echo "Error: Secret $MATCHED does not decode to password=rigpass"
exit 1
