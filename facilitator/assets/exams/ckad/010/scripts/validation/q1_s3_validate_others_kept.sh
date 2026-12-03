#!/bin/bash
# Check that the ConfigMaps without the expired label still exist in
# pine-project2, so a blanket deletion of all ConfigMaps is not accepted

NS=pine-project2

MISSING=""
for cm in cf-001122 cf-aabb01 cf-ccdd23 cf-eeff45 cf-334455; do
  if ! kubectl -n $NS get configmap $cm &> /dev/null; then
    MISSING="$MISSING $cm"
  fi
done

if [ -z "$MISSING" ]; then
  echo "✅ The non-expired ConfigMaps are still present in namespace '$NS'"
  exit 0
else
  echo "❌ ConfigMaps that should still exist were deleted from namespace '$NS':$MISSING"
  exit 1
fi
