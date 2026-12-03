#!/bin/bash

# Validate backends point at web-svc:6262 and api-svc:80, and api-svc exists.

WEBB=$(kubectl get ingress edge -n q16 -o jsonpath='{.spec.rules[0].http.paths[?(@.path=="/")].backend.service.name}:{.spec.rules[0].http.paths[?(@.path=="/")].backend.service.port.number}' 2> /dev/null)
APIB=$(kubectl get ingress edge -n q16 -o jsonpath='{.spec.rules[0].http.paths[?(@.path=="/api")].backend.service.name}:{.spec.rules[0].http.paths[?(@.path=="/api")].backend.service.port.number}' 2> /dev/null)

if [ "$WEBB" != "web-svc:6262" ]; then
    echo "Error: / backend is '$WEBB', expected web-svc:6262"
    exit 1
fi
if [ "$APIB" != "api-svc:80" ]; then
    echo "Error: /api backend is '$APIB', expected api-svc:80"
    exit 1
fi

if ! kubectl get service api-svc -n q16 > /dev/null 2>&1; then
    echo "Error: Service api-svc does not exist in namespace q16"
    exit 1
fi

APORT=$(kubectl get service api-svc -n q16 -o jsonpath='{.spec.ports[0].port}' 2> /dev/null)
if [ "$APORT" != "80" ]; then
    echo "Error: api-svc port is '$APORT', expected 80"
    exit 1
fi

echo "Success: backends are web-svc:6262 and api-svc:80"
exit 0
