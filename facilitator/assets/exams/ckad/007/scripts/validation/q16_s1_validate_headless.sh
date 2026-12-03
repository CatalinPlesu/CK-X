#!/bin/bash

# Validate the headless Service backend: clusterIP None, selector app=backend,
# one port named http on 8080, and 3 ready endpoint addresses

if ! kubectl get service backend -n q16 > /dev/null 2>&1; then
    echo "Error: Service 'backend' does not exist in namespace q16"
    exit 1
fi

CIP=$(kubectl get service backend -n q16 -o jsonpath='{.spec.clusterIP}' 2>/dev/null)
SELECTOR=$(kubectl get service backend -n q16 -o jsonpath='{.spec.selector.app}' 2>/dev/null)
PORTNAME=$(kubectl get service backend -n q16 -o jsonpath='{.spec.ports[0].name}' 2>/dev/null)
PORT=$(kubectl get service backend -n q16 -o jsonpath='{.spec.ports[0].port}' 2>/dev/null)

if [ "$CIP" != "None" ]; then
    echo "Error: clusterIP is '$CIP' (expected None) - a Service's clusterIP is immutable, DELETE and recreate it"
    exit 1
fi
if [ "$SELECTOR" != "backend" ]; then
    echo "Error: service selector app='$SELECTOR' (expected backend)"
    exit 1
fi
if [ "$PORTNAME" != "http" ] || [ "$PORT" != "8080" ]; then
    echo "Error: port name/port is '$PORTNAME'/'$PORT' (expected a port named http on 8080)"
    exit 1
fi

READY=0
for i in $(seq 1 10); do
    READY=$(kubectl get endpoints backend -n q16 -o jsonpath='{.subsets[*].addresses[*].ip}' 2>/dev/null | wc -w)
    [ "$READY" -ge 3 ] 2>/dev/null && break
    sleep 3
done

if [ "${READY:-0}" -ge 3 ] 2>/dev/null; then
    echo "Success: backend is headless with named port http/8080 and $READY ready endpoints"
    exit 0
else
    echo "Error: backend has only '$READY' ready endpoint addresses; expected 3"
    exit 1
fi
