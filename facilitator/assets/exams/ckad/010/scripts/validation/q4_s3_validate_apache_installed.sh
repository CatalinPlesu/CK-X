#!/bin/bash
# Check that Helm release internal-issue-report-apache is installed in birch
# from the examcharts/apache chart

NS=birch
RELEASE=internal-issue-report-apache

if [ -z "$HOME" ]; then
  export HOME=/home/candidate
fi

CHART=$(helm -n $NS ls -a -o json 2> /dev/null | jq -r '.[] | select(.name=="'$RELEASE'") | .chart')

if [[ "$CHART" == apache-* ]]; then
  echo "✅ Helm release '$RELEASE' is installed from chart '$CHART'"
  exit 0
else
  echo "❌ Helm release '$RELEASE' should be installed from the examcharts/apache chart (got: '${CHART:-not found}')"
  exit 1
fi
