#!/bin/bash
# Check that the container of Job neb-new-job is named neb-new-job-container

NS=neptune
JOB=neb-new-job

NAME=$(kubectl -n $NS get job $JOB -o jsonpath='{.spec.template.spec.containers[0].name}' 2> /dev/null)

if [ "$NAME" = "neb-new-job-container" ]; then
  echo "✅ Container is named 'neb-new-job-container'"
  exit 0
else
  echo "❌ Container name should be 'neb-new-job-container' (got: '${NAME:-not found}')"
  exit 1
fi
