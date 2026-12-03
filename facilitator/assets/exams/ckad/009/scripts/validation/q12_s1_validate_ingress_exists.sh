#!/bin/bash
# Check that Ingress titan-ing exists in namespace titan

NS=titan
ING=titan-ing

if kubectl -n $NS get ingress $ING &> /dev/null; then
  echo "✅ Ingress '$ING' exists in namespace '$NS'"
  exit 0
else
  echo "❌ Ingress '$ING' not found in namespace '$NS'"
  exit 1
fi
