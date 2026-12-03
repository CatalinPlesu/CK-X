#!/bin/bash

# Validate the mounted configmap file inside the pod.

VAL=$(kubectl exec cm-user -n q09 -- cat /etc/app/settings 2> /dev/null)
if [ "$VAL" != "maintenance" ]; then
    echo "Error: /etc/app/settings inside cm-user is '$VAL', expected maintenance"
    exit 1
fi

echo "Success: /etc/app/settings exists with the configmap content"
exit 0
