#!/bin/bash
# Check that no ConfigMaps with label purpose=expired are left in pine-project2

NS=pine-project2

if ! kubectl get namespace $NS &> /dev/null; then
  echo "❌ Namespace '$NS' not found"
  exit 1
fi

COUNT=$(kubectl -n $NS get configmaps -l purpose=expired --no-headers 2> /dev/null | wc -l)

if [ "$COUNT" -eq 0 ]; then
  echo "✅ No ConfigMaps with label purpose=expired left in namespace '$NS'"
  exit 0
else
  echo "❌ There are still $COUNT ConfigMaps with label purpose=expired in namespace '$NS':"
  kubectl -n $NS get configmaps -l purpose=expired --no-headers 2> /dev/null | awk '{print "   " $1}'
  exit 1
fi
