#!/bin/bash
# Check that Deployment holy-api exists in namespace pluto

NS=pluto
DEPLOY=holy-api

if kubectl -n $NS get deployment $DEPLOY &> /dev/null; then
  echo "✅ Deployment '$DEPLOY' exists in namespace '$NS'"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' not found in namespace '$NS'"
  exit 1
fi
