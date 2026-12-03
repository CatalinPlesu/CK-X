#!/bin/bash
# Check that Job neb-new-job has a single container

NS=neptune
JOB=neb-new-job

COUNT=$(kubectl -n $NS get job $JOB -o jsonpath='{.spec.template.spec.containers}' 2> /dev/null | jq 'length' 2> /dev/null)

if [ "$COUNT" = "1" ]; then
  echo "✅ Job '$JOB' has a single container"
  exit 0
else
  echo "❌ Job '$JOB' should have exactly 1 container (got: '${COUNT:-unknown}')"
  exit 1
fi
