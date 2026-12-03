#!/bin/bash

# Validate web-svc: ClusterIP, port 6262 named http targeting http.

if ! kubectl get service web-svc -n q16 > /dev/null 2>&1; then
    echo "Error: Service web-svc does not exist in namespace q16"
    exit 1
fi

TYPE=$(kubectl get service web-svc -n q16 -o jsonpath='{.spec.type}' 2> /dev/null)
PORT=$(kubectl get service web-svc -n q16 -o jsonpath='{.spec.ports[0].port}' 2> /dev/null)
NAME=$(kubectl get service web-svc -n q16 -o jsonpath='{.spec.ports[0].name}' 2> /dev/null)
TP=$(kubectl get service web-svc -n q16 -o jsonpath='{.spec.ports[0].targetPort}' 2> /dev/null)

if [ "$TYPE" != "ClusterIP" ]; then echo "Error: web-svc type is '$TYPE', expected ClusterIP"; exit 1; fi
if [ "$PORT" != "6262" ]; then echo "Error: web-svc port is '$PORT', expected 6262"; exit 1; fi
if [ "$NAME" != "http" ]; then echo "Error: web-svc port name is '$NAME', expected http"; exit 1; fi
if [ "$TP" != "http" ] && [ "$TP" != "80" ]; then echo "Error: web-svc targetPort is '$TP', expected http (80)"; exit 1; fi

echo "Success: web-svc serves 6262 -> http on ClusterIP"
exit 0
