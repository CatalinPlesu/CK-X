#!/bin/bash
# Check that Deployment holy-api has a single container

NS=pluto
DEPLOY=holy-api

COUNT=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.template.spec.containers}' 2> /dev/null | jq 'length' 2> /dev/null)

if [ "$COUNT" = "1" ]; then
  echo "✅ Deployment '$DEPLOY' has a single container"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' should have exactly 1 container (got: '${COUNT:-unknown}')"
  exit 1
fi
