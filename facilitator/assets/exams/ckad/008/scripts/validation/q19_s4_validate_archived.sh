#!/bin/bash

# Validate the archiver pod wrote through the PVC.

sleep 15

if ! kubectl get pod archiver -n q19 > /dev/null 2>&1; then
    echo "Error: pod archiver does not exist in namespace q19"
    exit 1
fi

CONTENT=$(kubectl exec archiver -n q19 -- cat /data/archived.txt 2> /dev/null)
if [ "$CONTENT" != "q19-ok" ]; then
    echo "Error: /data/archived.txt inside archiver is '$CONTENT', expected q19-ok"
    exit 1
fi

MNT=$(kubectl get pod archiver -n q19 -o jsonpath='{.spec.containers[0].volumeMounts[?(@.mountPath=="/data")].name}' 2> /dev/null)
CLAIM=$(kubectl get pod archiver -n q19 -o jsonpath="{.spec.volumes[?(@.persistentVolumeClaim.claimName=='data-pvc')].name}" 2> /dev/null)
if [ -z "$MNT" ] || [ "$MNT" != "$CLAIM" ]; then
    echo "Error: archiver does not mount the data-pvc claim at /data"
    exit 1
fi

echo "Success: archiver wrote q19-ok through the mounted PVC"
exit 0
