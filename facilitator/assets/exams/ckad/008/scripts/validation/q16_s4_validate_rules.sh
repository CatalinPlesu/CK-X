#!/bin/bash

# Validate host shop.local with two Prefix routes / and /api.

HOST=$(kubectl get ingress edge -n q16 -o jsonpath='{.spec.rules[0].host}' 2> /dev/null)
if [ "$HOST" != "shop.local" ]; then
    echo "Error: Ingress host is '$HOST', expected shop.local"
    exit 1
fi

ROOTPATH=$(kubectl get ingress edge -n q16 -o jsonpath='{.spec.rules[0].http.paths[?(@.path=="/")].pathType}' 2> /dev/null)
APIPATH=$(kubectl get ingress edge -n q16 -o jsonpath='{.spec.rules[0].http.paths[?(@.path=="/api")].pathType}' 2> /dev/null)
NRULES=$(kubectl get ingress edge -n q16 -o jsonpath='{.spec.rules[0].http.paths[*].path}' 2> /dev/null | wc -w)

if [ "${NRULES}" -ne 2 ]; then
    echo "Error: Ingress has $NRULES path(s), expected 2 (/ and /api)"
    exit 1
fi
if [ "$ROOTPATH" != "Prefix" ] || [ "$APIPATH" != "Prefix" ]; then
    echo "Error: pathTypes are root=$ROOTPATH api=$APIPATH, expected Prefix/Prefix"
    exit 1
fi

echo "Success: shop.local routes / and /api with pathType Prefix"
exit 0
