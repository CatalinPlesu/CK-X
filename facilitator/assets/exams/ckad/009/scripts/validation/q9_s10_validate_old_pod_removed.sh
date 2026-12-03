#!/bin/bash
# Check that the original pod holy-api has been removed from namespace pluto

NS=pluto
POD=holy-api

if kubectl -n $NS get pod $POD &> /dev/null; then
  echo "❌ Pod '$POD' still exists in namespace '$NS', it should be removed"
  exit 1
else
  echo "✅ Pod '$POD' no longer exists in namespace '$NS'"
  exit 0
fi
