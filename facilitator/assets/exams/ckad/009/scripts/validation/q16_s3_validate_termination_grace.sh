#!/bin/bash
# Check that Deployment harvester pods have terminationGracePeriodSeconds 60

NS=titan
DEPLOY=harvester

GRACE=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.template.spec.terminationGracePeriodSeconds}' 2> /dev/null)

if [ "$GRACE" = "60" ]; then
  echo "✅ Pod template has terminationGracePeriodSeconds 60"
  exit 0
else
  echo "❌ Pod template should have terminationGracePeriodSeconds 60 (got: '${GRACE:-default (30)}')"
  exit 1
fi
