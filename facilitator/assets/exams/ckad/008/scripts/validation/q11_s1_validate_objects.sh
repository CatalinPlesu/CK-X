#!/bin/bash

# Validate the LimitRange and ResourceQuota objects with exact values.

if ! kubectl get limitrange mem-range -n q11 > /dev/null 2>&1; then
    echo "Error: LimitRange mem-range does not exist in namespace q11"
    exit 1
fi

MAX=$(kubectl get limitrange mem-range -n q11 -o jsonpath='{.spec.limits[0].max.memory}' 2> /dev/null)
MIN=$(kubectl get limitrange mem-range -n q11 -o jsonpath='{.spec.limits[0].min.memory}' 2> /dev/null)
if [ "$MAX" != "500Mi" ] || [ "$MIN" != "100Mi" ]; then
    echo "Error: LimitRange memory bounds are min=$MIN max=$MAX, expected 100Mi/500Mi"
    exit 1
fi

if ! kubectl get resourcequota team-quota -n q11 > /dev/null 2>&1; then
    echo "Error: ResourceQuota team-quota does not exist in namespace q11"
    exit 1
fi

QRQ=$(kubectl get resourcequota team-quota -n q11 -o jsonpath='{.spec.hard.requests\.cpu}' 2> /dev/null)
QRM=$(kubectl get resourcequota team-quota -n q11 -o jsonpath='{.spec.hard.requests\.memory}' 2> /dev/null)
QLC=$(kubectl get resourcequota team-quota -n q11 -o jsonpath='{.spec.hard.limits\.cpu}' 2> /dev/null)
QLM=$(kubectl get resourcequota team-quota -n q11 -o jsonpath='{.spec.hard.limits\.memory}' 2> /dev/null)
if [ "$QRQ" != "1" ] || [ "$QRM" != "1Gi" ] || [ "$QLC" != "2" ] || [ "$QLM" != "2Gi" ]; then
    echo "Error: ResourceQuota hard values are req=$QRQ/$QRM lim=$QLC/$QLM, expected 1/1Gi and 2/2Gi"
    exit 1
fi

echo "Success: mem-range and team-quota exist with the exact task values"
exit 0
