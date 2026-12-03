#!/bin/bash
# Check that ConfigMap configmap-web-moon-html exists

NS=moon
CM=configmap-web-moon-html

if kubectl -n $NS get configmap $CM &> /dev/null; then
  echo "✅ ConfigMap '$CM' exists in namespace '$NS'"
  exit 0
else
  echo "❌ ConfigMap '$CM' not found in namespace '$NS'"
  exit 1
fi
