#!/bin/bash
# Check that HPA hpa-cherry is applied live in cherry with the fixed spec

NS=cherry
HPA=hpa-cherry

JSON=$(kubectl -n $NS get hpa $HPA -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ HPA '$HPA' not found in namespace '$NS'. Was it applied?"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  .apiVersion == "autoscaling/v2" and
  .spec.minReplicas == 2 and
  .spec.maxReplicas == 5 and
  ([.spec.metrics[]? | select(.resource.name=="cpu") | .resource.target.averageUtilization] | .[0] == 50) and
  ([.spec.metrics[]? | select(.resource.name=="memory") | .resource.target.averageUtilization] | .[0] == 80)')

if [ "$RESULT" = "true" ]; then
  echo "✅ HPA '$HPA' applied with autoscaling/v2, min 2, max 5, cpu 50 and memory 80"
  exit 0
else
  echo "❌ HPA '$HPA' should be applied with apiVersion autoscaling/v2, minReplicas 2, maxReplicas 5, cpu 50 and memory 80"
  exit 1
fi
