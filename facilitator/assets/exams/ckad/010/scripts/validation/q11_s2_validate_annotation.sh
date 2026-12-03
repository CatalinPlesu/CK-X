#!/bin/bash
# Check that ConfigMap walnut-config in walnut has annotation
# exam.dojo/team: walnut

NS=walnut
CM=walnut-config

ANNOTATION=$(kubectl -n $NS get configmap $CM -o jsonpath='{.metadata.annotations.exam\.dojo/team}' 2> /dev/null)

if [ "$ANNOTATION" = "walnut" ]; then
  echo "✅ ConfigMap '$CM' has annotation exam.dojo/team: walnut"
  exit 0
else
  echo "❌ ConfigMap '$CM' should have annotation exam.dojo/team: walnut (got: '${ANNOTATION:-not set}')"
  exit 1
fi
