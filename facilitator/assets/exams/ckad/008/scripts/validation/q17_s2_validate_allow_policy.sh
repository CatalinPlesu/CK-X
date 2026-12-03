#!/bin/bash

# Validate api-allow: ingress only from access=granted on port 80.

if ! kubectl get networkpolicy api-allow -n q17 > /dev/null 2>&1; then
    echo "Error: NetworkPolicy api-allow does not exist in namespace q17"
    exit 1
fi

SEL=$(kubectl get networkpolicy api-allow -n q17 -o jsonpath='{.spec.podSelector.matchLabels.app}' 2> /dev/null)
FROM=$(kubectl get networkpolicy api-allow -n q17 -o jsonpath='{.spec.ingress[0].from[0].podSelector.matchLabels.access}' 2> /dev/null)
PORT=$(kubectl get networkpolicy api-allow -n q17 -o jsonpath='{.spec.ingress[0].ports[0].port}' 2> /dev/null)

if [ "$SEL" != "api" ]; then
    echo "Error: api-allow podSelector targets '$SEL', expected app=api"
    exit 1
fi
if [ "$FROM" != "granted" ]; then
    echo "Error: api-allow admits from '$FROM', expected only access=granted pods"
    exit 1
fi
if [ "$PORT" != "80" ]; then
    echo "Error: api-allow port is '$PORT', expected 80"
    exit 1
fi

echo "Success: api-allow admits only access=granted pods on port 80"
exit 0
