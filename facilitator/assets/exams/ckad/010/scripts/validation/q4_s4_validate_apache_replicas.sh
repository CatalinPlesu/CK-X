#!/bin/bash
# Check that Helm release internal-issue-report-apache exists, comes from the
# examcharts/apache chart, and its Deployment runs 2 replicas

NS=birch
RELEASE=internal-issue-report-apache
DEPLOY=internal-issue-report-apache

if [ -z "$HOME" ]; then
  export HOME=/home/candidate
fi

CHART=$(helm -n $NS ls -a -o json 2> /dev/null | jq -r '.[] | select(.name=="'$RELEASE'") | .chart')

if [[ "$CHART" != apache-* ]]; then
  echo "❌ Helm release '$RELEASE' not found or not installed from the apache chart (got chart: '${CHART:-none}')"
  exit 1
fi

# Wait for the Deployment so a freshly installed release is not punished for
# pulling images
for i in $(seq 1 20); do
  READY=$(kubectl -n $NS get deploy $DEPLOY -o jsonpath='{.status.readyReplicas}' 2> /dev/null)
  [ "$READY" = "2" ] && break
  sleep 3
done

REPLICAS=$(kubectl -n $NS get deploy $DEPLOY -o jsonpath='{.spec.replicas}' 2> /dev/null)
READY=$(kubectl -n $NS get deploy $DEPLOY -o jsonpath='{.status.readyReplicas}' 2> /dev/null)

if [ "$REPLICAS" = "2" ] && [ "$READY" = "2" ]; then
  echo "✅ Release '$RELEASE' ($CHART) runs a Deployment with 2/2 ready replicas"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' should have 2 requested and 2 ready replicas (got: requested=${REPLICAS:-none}, ready=${READY:-0})"
  exit 1
fi
