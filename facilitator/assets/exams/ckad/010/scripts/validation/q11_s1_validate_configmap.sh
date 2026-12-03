#!/bin/bash
# Check that ConfigMap walnut-config in walnut holds the greeting and target
# values from the Deployment

NS=walnut
CM=walnut-config

JSON=$(kubectl -n $NS get configmap $CM -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ ConfigMap '$CM' not found in namespace '$NS'"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  .data.greeting == "Very well welcome to" and .data.target == "Team Cedar"')

if [ "$RESULT" = "true" ]; then
  echo "✅ ConfigMap '$CM' has greeting and target with the values from the Deployment"
  exit 0
else
  echo "❌ ConfigMap '$CM' should have key greeting: 'Very well welcome to' and key target: 'Team Cedar'"
  kubectl -n $NS get configmap $CM -o jsonpath='{.data}' 2> /dev/null
  echo ""
  exit 1
fi
