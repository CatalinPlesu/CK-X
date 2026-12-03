#!/bin/bash
# Check that Job neb-new-job has parallelism of two

NS=neptune
JOB=neb-new-job

PARALLELISM=$(kubectl -n $NS get job $JOB -o jsonpath='{.spec.parallelism}' 2> /dev/null)

if [ "$PARALLELISM" = "2" ]; then
  echo "✅ Job '$JOB' has parallelism 2"
  exit 0
else
  echo "❌ Job '$JOB' should have parallelism 2 (got: '${PARALLELISM:-not set}')"
  exit 1
fi
