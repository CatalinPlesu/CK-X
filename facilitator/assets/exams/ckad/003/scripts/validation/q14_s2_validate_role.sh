#!/bin/bash

# Validate the Role permissions
if ! kubectl get role config-reader -n silk &> /dev/null; then
    echo "Error: Role 'config-reader' missing in namespace 'silk'"
    exit 1
fi
VERBS=$(kubectl get role config-reader -n silk -o jsonpath='{.rules[*].verbs[*]}' 2>/dev/null)
RESOURCES=$(kubectl get role config-reader -n silk -o jsonpath='{.rules[*].resources[*]}' 2>/dev/null)
if [[ "$VERBS" == *"get"* && "$VERBS" == *"list"* && "$VERBS" == *"watch"* \
      && "$RESOURCES" == *"configmaps"* && "$RESOURCES" == *"secrets"* ]]; then
    echo "Success: Role 'config-reader' has the correct verbs and resources"
    exit 0
else
    echo "Error: Role 'config-reader' permissions incorrect (verbs: $VERBS / resources: $RESOURCES)"
    exit 1
fi
