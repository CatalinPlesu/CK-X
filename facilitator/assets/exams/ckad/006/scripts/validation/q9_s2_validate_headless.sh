#!/bin/bash

# Validate the headless service db-svc (clusterIP None, selector app=db)

if ! kubectl get service db-svc -n headless &> /dev/null; then
    echo "Error: Service 'db-svc' does not exist in namespace headless"
    exit 1
fi

CIP=$(kubectl get service db-svc -n headless -o jsonpath='{.spec.clusterIP}' 2>/dev/null)
SEL=$(kubectl get service db-svc -n headless -o jsonpath='{.spec.selector.app}' 2>/dev/null)

if [ "$CIP" = "None" ] && [ "$SEL" = "db" ]; then
    echo "Success: db-svc is headless (clusterIP None) and selects app=db"
    exit 0
else
    echo "Error: db-svc wrong - clusterIP '$CIP' (expected None), selector.app '$SEL' (expected db)"
    exit 1
fi
