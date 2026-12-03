#!/bin/bash
# Check that Job neb-new-job has succeeded three times

NS=neptune
JOB=neb-new-job

SUCCEEDED=$(kubectl -n $NS get job $JOB -o jsonpath='{.status.succeeded}' 2> /dev/null)

if [ "$SUCCEEDED" = "3" ]; then
  echo "✅ Job '$JOB' has 3 succeeded pods"
  exit 0
else
  echo "❌ Job '$JOB' should have 3 succeeded pods (got: '${SUCCEEDED:-0}')"
  exit 1
fi
