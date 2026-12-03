#!/bin/bash

# Validate the pod consumes the configmap as env var AND volume.

if ! kubectl get pod cm-user -n q09 > /dev/null 2>&1; then
    echo "Error: pod cm-user does not exist in namespace q09"
    exit 1
fi

ENVREF=$(kubectl get pod cm-user -n q09 -o jsonpath='{.spec.containers[0].env[?(@.name=="APP_MODE")].valueFrom.configMapKeyRef.name}' 2> /dev/null)
ENVKEY=$(kubectl get pod cm-user -n q09 -o jsonpath='{.spec.containers[0].env[?(@.name=="APP_MODE")].valueFrom.configMapKeyRef.key}' 2> /dev/null)
MNT=$(kubectl get pod cm-user -n q09 -o jsonpath='{.spec.containers[0].volumeMounts[?(@.mountPath=="/etc/app")].name}' 2> /dev/null)
VOLCM=$(kubectl get pod cm-user -n q09 -o jsonpath="{.spec.volumes[?(@.configMap.name=='appconf')].name}" 2> /dev/null)

if [ "$ENVREF" != "appconf" ] || [ "$ENVKEY" != "settings" ]; then
    echo "Error: APP_MODE is not sourced from configmap appconf key settings"
    exit 1
fi
if [ -z "$MNT" ] || [ "$MNT" != "$VOLCM" ]; then
    echo "Error: the appconf configmap is not mounted as a volume at /etc/app"
    exit 1
fi

echo "Success: cm-user consumes appconf as env var and volume mount"
exit 0
