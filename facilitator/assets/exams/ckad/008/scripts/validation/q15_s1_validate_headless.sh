#!/bin/bash

# Validate Service backend is headless with one port 8080 named http.

if ! kubectl get service backend -n q15 > /dev/null 2>&1; then
    echo "Error: Service backend does not exist in namespace q15"
    exit 1
fi

CIP=$(kubectl get service backend -n q15 -o jsonpath='{.spec.clusterIP}' 2> /dev/null)
PORT=$(kubectl get service backend -n q15 -o jsonpath='{.spec.ports[0].port}' 2> /dev/null)
NAME=$(kubectl get service backend -n q15 -o jsonpath='{.spec.ports[0].name}' 2> /dev/null)
CNT=$(kubectl get service backend -n q15 -o jsonpath='{.spec.ports[*].name}' 2> /dev/null | wc -w)

if [ "$CIP" != "None" ]; then
    echo "Error: Service backend clusterIP is '$CIP', expected None (headless requires delete + recreate)"
    exit 1
fi
if [ "$PORT" != "8080" ] || [ "$NAME" != "http" ]; then
    echo "Error: Service port is '$PORT' named '$NAME', expected 8080 named http"
    exit 1
fi
if [ "${CNT}" -ne 1 ]; then
    echo "Error: Service has $CNT ports, expected exactly ONE"
    exit 1
fi

echo "Success: Service backend is headless with a single 8080/http port"
exit 0
