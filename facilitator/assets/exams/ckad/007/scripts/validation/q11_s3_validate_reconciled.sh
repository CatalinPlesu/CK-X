#!/bin/bash

# Validate the operator reconciled BOTH Certs into Secrets:
# site-tls hosts key == example.org,www.example.org (comma-joined, compared
# as a set) + annotation exam/expires-days=90; api-tls hosts api.example.org
# + annotation 30. (status.phase is set by the controller itself - reading
# it is safe because THIS question's controller owns it.)

if ! kubectl get secret site-tls -n q11 &> /dev/null; then
    echo "Error: Secret 'site-tls' does not exist in q11 - operator did not reconcile Cert site"
    exit 1
fi
if ! kubectl get secret api-tls -n q11 &> /dev/null; then
    echo "Error: Secret 'api-tls' does not exist in q11 - operator did not reconcile Cert api"
    exit 1
fi

SITE_HOSTS=$(kubectl get secret site-tls -n q11 -o jsonpath='{.data.hosts}' 2>/dev/null | base64 -d)
SITE_DAYS=$(kubectl get secret site-tls -n q11 -o jsonpath='{.metadata.annotations.exam/expires-days}' 2>/dev/null)
API_HOSTS=$(kubectl get secret api-tls -n q11 -o jsonpath='{.data.hosts}' 2>/dev/null | base64 -d)
API_DAYS=$(kubectl get secret api-tls -n q11 -o jsonpath='{.metadata.annotations.exam/expires-days}' 2>/dev/null)

# order-insensitive comparison of a comma-joined list
SITE_SORTED=$(echo "$SITE_HOSTS" | tr ',' '\n' | sort | tr '\n' ',' | sed 's/,$//')

if [ "$SITE_SORTED" = "example.org,www.example.org" ] && [ "$SITE_DAYS" = "90" ] \
   && [ "$API_HOSTS" = "api.example.org" ] && [ "$API_DAYS" = "30" ]; then
    echo "Success: Secrets reconciled - site-tls hosts=$SITE_HOSTS days=$SITE_DAYS, api-tls hosts=$API_HOSTS days=$API_DAYS"
    exit 0
else
    echo "Error: reconciliation wrong - site-tls hosts '$SITE_HOSTS' (want example.org,www.example.org) annotation '$SITE_DAYS' (want 90); api-tls hosts '$API_HOSTS' (want api.example.org) annotation '$API_DAYS' (want 30)"
    exit 1
fi
