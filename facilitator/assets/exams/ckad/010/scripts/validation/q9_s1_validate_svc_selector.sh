#!/bin/bash
# Check that Service manager-api-svc in pine selects the Pods of Deployment
# manager-api-deployment (its selector must match the Deployment selector)

NS=pine
SVC=manager-api-svc
DEPLOY=manager-api-deployment

SVC_SELECTOR=$(kubectl -n $NS get service $SVC -o json 2> /dev/null | jq -r '.spec.selector // {} | to_entries | sort_by(.key) | map("\(.key)=\(.value)") | join(",")')
DEPLOY_SELECTOR=$(kubectl -n $NS get deploy $DEPLOY -o json 2> /dev/null | jq -r '.spec.selector.matchLabels // {} | to_entries | sort_by(.key) | map("\(.key)=\(.value)") | join(",")')

if [ -n "$SVC_SELECTOR" ] && [ "$SVC_SELECTOR" = "$DEPLOY_SELECTOR" ]; then
  echo "✅ Service '$SVC' selector matches the Deployment Pods ($SVC_SELECTOR)"
  exit 0
else
  echo "❌ Service '$SVC' selector should match the Deployment selector (service: '${SVC_SELECTOR:-empty}', deployment: '${DEPLOY_SELECTOR:-unknown}')"
  exit 1
fi
