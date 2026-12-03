#!/bin/bash

# Validate Q5 check 4: the cluster Secret web-secret-<hash> decodes token=abc123

SECRET_NAMES=$(kubectl get secrets -n q05 -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' 2>/dev/null | grep -E '^web-secret-[a-z0-9]+$')

if [ -z "$SECRET_NAMES" ]; then
    if ! kubectl kustomize /opt/course/5 > /dev/null 2>&1; then
        echo "Error: no web-secret-<hash> Secret in q05 - kubectl kustomize /opt/course/5 still fails, repair the kustomization first"
        exit 1
    fi
    echo "Error: no web-secret-<hash> Secret found in namespace q05 - did you run kubectl apply -k /opt/course/5?"
    exit 1
fi

FOUND=0
FOUND_SECRET=""
for SECRET in $SECRET_NAMES; do
    TOKEN_B64=$(kubectl get secret "$SECRET" -n q05 -o jsonpath='{.data.token}' 2>/dev/null)
    TOKEN=$(printf '%s' "$TOKEN_B64" | base64 -d 2>/dev/null)
    if [ "$TOKEN" = "abc123" ]; then
        FOUND=1
        FOUND_SECRET="$SECRET"
        break
    fi
done

if [ "$FOUND" = "1" ]; then
    echo "Success: Secret $FOUND_SECRET decodes to token=abc123"
    exit 0
fi

echo "Error: no web-secret-<hash> Secret in q05 whose token decodes to abc123"
exit 1
