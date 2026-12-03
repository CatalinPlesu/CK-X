#!/bin/bash
# Check that the container of Job neb-new-job uses image busybox:1

NS=neptune
JOB=neb-new-job

IMAGE=$(kubectl -n $NS get job $JOB -o jsonpath='{.spec.template.spec.containers[0].image}' 2> /dev/null)

if [ "$IMAGE" = "busybox:1" ]; then
  echo "✅ Container uses image 'busybox:1'"
  exit 0
else
  echo "❌ Container image should be 'busybox:1' (got: '${IMAGE:-not found}')"
  exit 1
fi
