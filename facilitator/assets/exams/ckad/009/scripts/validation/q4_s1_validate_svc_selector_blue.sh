#!/bin/bash
# Check that Service web-svc selector also matches version=blue (and still app=web)

NS=venus
SVC=web-svc

SELECTOR=$(kubectl -n $NS get service $SVC -o jsonpath='{.spec.selector}' 2> /dev/null)

APP=$(echo "$SELECTOR" | jq -r '.app // empty' 2> /dev/null)
VERSION=$(echo "$SELECTOR" | jq -r '.version // empty' 2> /dev/null)

if [ "$APP" = "web" ] && [ "$VERSION" = "blue" ]; then
  echo "✅ Service '$SVC' selector matches app=web and version=blue"
  exit 0
else
  echo "❌ Service '$SVC' selector should match app=web and version=blue (got: $SELECTOR)"
  exit 1
fi
