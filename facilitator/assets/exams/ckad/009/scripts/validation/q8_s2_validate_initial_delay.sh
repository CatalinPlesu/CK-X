#!/bin/bash
# Check that the slow-starter startupProbe has initialDelaySeconds of 10

NS=ceres
DEPLOY=slow-starter

DELAY=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.template.spec.containers[0].startupProbe.initialDelaySeconds}' 2> /dev/null)

if [ "$DELAY" = "10" ]; then
  echo "✅ startupProbe initialDelaySeconds is 10"
  exit 0
else
  echo "❌ startupProbe initialDelaySeconds should be 10 (got: '${DELAY:-not set}')"
  exit 1
fi
