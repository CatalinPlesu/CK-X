#!/bin/bash
# Check that Pod project-plt-6cc-api exists in elm

NS=elm
POD=project-plt-6cc-api

if kubectl -n $NS get pod $POD > /dev/null 2>&1; then
  echo "✅ Pod '$POD' exists in namespace '$NS'"
  exit 0
else
  echo "❌ Pod '$POD' not found in namespace '$NS'"
  exit 1
fi
