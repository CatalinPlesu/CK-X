#!/bin/bash
# Check that Helm release internal-issue-report-apiv2 runs a newer version of
# chart examcharts/nginx than the initially installed 18.1.14

NS=birch
RELEASE=internal-issue-report-apiv2

if [ -z "$HOME" ]; then
  export HOME=/home/candidate
fi

CHART=$(helm -n $NS ls -a -o json 2> /dev/null | jq -r '.[] | select(.name=="'$RELEASE'") | .chart')

if [ -z "$CHART" ]; then
  echo "❌ Helm release '$RELEASE' not found in namespace '$NS'"
  exit 1
fi

VERSION=${CHART#nginx-}

NEWER=$(printf '%s\n18.1.14\n' "$VERSION" | sort -V | tail -1)

if [ "$VERSION" != "18.1.14" ] && [ "$NEWER" = "$VERSION" ]; then
  echo "✅ Release '$RELEASE' is on chart version $VERSION, newer than 18.1.14"
  exit 0
else
  echo "❌ Release '$RELEASE' should be upgraded to a chart version newer than 18.1.14 (got: '$VERSION')"
  exit 1
fi
