#!/bin/bash

# Validate the pod is Running on the node.

sleep 20

NODE=$(kubectl get nodes --no-headers 2> /dev/null | awk '/Ready/{print $1; exit}')
PN=$(kubectl get pod t-pod -n q08 -o jsonpath='{.spec.nodeName}' 2> /dev/null)
PHASE=$(kubectl get pod t-pod -n q08 -o jsonpath='{.status.phase}' 2> /dev/null)

if [ "$PHASE" != "Running" ]; then
    kubectl get pod t-pod -n q08 2> /dev/null
    echo "Error: pod t-pod is in phase '$PHASE', expected Running"
    exit 1
fi
if [ "$PN" != "$NODE" ]; then
    echo "Error: pod t-pod landed on '$PN' but the labeled node is $NODE"
    exit 1
fi

echo "Success: t-pod is Running on $NODE"
exit 0
