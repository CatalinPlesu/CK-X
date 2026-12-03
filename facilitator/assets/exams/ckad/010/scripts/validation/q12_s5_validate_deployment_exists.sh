#!/bin/bash
# Check that Deployment project-mapleflower exists in maple

NS=maple
DEPLOY=project-mapleflower

if kubectl -n $NS get deploy $DEPLOY > /dev/null 2>&1; then
  echo "✅ Deployment '$DEPLOY' exists in namespace '$NS'"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' not found in namespace '$NS'"
  exit 1
fi
