#!/bin/bash
# Check that Job neb-new-job exists

NS=neptune
JOB=neb-new-job

if kubectl -n $NS get job $JOB &> /dev/null; then
  echo "✅ Job '$JOB' exists in namespace '$NS'"
  exit 0
else
  echo "❌ Job '$JOB' not found in namespace '$NS'"
  exit 1
fi
