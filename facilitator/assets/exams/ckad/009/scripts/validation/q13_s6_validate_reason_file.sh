#!/bin/bash
# Check that /course/13/pvc-126-reason contains the event message explaining
# why the PVC stays Pending

FILE=/course/13/pvc-126-reason

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

if grep -q "moon-retainer" "$FILE"; then
  echo "✅ File '$FILE' explains the waiting for the external provisioner 'moon-retainer'"
  exit 0
else
  echo "❌ File '$FILE' should contain the event message (tip: describe the PVC and copy the event mentioning 'moon-retainer')"
  exit 1
fi
