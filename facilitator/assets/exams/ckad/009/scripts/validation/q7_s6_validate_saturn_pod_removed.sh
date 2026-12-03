#!/bin/bash
# Check that the old pod webserver-sat-003 has been removed from namespace saturn

NS=saturn
POD=webserver-sat-003

if kubectl -n $NS get pod $POD &> /dev/null; then
  echo "❌ Pod '$POD' still exists in namespace '$NS', it should be removed"
  exit 1
else
  echo "✅ Pod '$POD' no longer exists in namespace '$NS'"
  exit 0
fi
