#!/bin/bash
# Check that Secret secret1 exists in willow

NS=willow
SECRET=secret1

if kubectl -n $NS get secret $SECRET > /dev/null 2>&1; then
  echo "✅ Secret '$SECRET' exists in namespace '$NS'"
  exit 0
else
  echo "❌ Secret '$SECRET' not found in namespace '$NS'"
  exit 1
fi
