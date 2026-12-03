#!/bin/bash

# Validate Q5 check 3: the cluster ConfigMap web-config-<hash> carries
# MODE=prod, REGION=eu and the settings.conf content retries=3

CM_NAMES=$(kubectl get configmaps -n q05 -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' 2>/dev/null | grep -E '^web-config-[a-z0-9]+$')

if [ -z "$CM_NAMES" ]; then
    if ! kubectl kustomize /opt/course/5 > /dev/null 2>&1; then
        echo "Error: no web-config-<hash> ConfigMap in q05 - kubectl kustomize /opt/course/5 still fails, repair the kustomization first"
        exit 1
    fi
    echo "Error: no web-config-<hash> ConfigMap found in namespace q05 - did you run kubectl apply -k /opt/course/5?"
    exit 1
fi

FOUND=0
FOUND_CM=""
for CM in $CM_NAMES; do
    MODE=$(kubectl get configmap "$CM" -n q05 -o jsonpath='{.data.MODE}' 2>/dev/null)
    REGION=$(kubectl get configmap "$CM" -n q05 -o jsonpath='{.data.REGION}' 2>/dev/null)
    CONF_OK=$(kubectl get configmap "$CM" -n q05 -o yaml 2>/dev/null | grep -A1 '^  settings.conf:' | grep -c 'retries=3')
    if [ "$MODE" = "prod" ] && [ "$REGION" = "eu" ] && [ "$CONF_OK" -ge 1 ]; then
        FOUND=1
        FOUND_CM="$CM"
        break
    fi
done

if [ "$FOUND" = "1" ]; then
    echo "Success: ConfigMap $FOUND_CM carries MODE=prod, REGION=eu and settings.conf with retries=3"
    exit 0
fi

echo "Error: no web-config-<hash> ConfigMap in q05 with MODE=prod, REGION=eu and settings.conf content retries=3"
exit 1
