#!/bin/bash
# Check that /course/7/hpa.yaml sets minReplicas 2 and maxReplicas 5

FILE=/course/7/hpa.yaml

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

if grep -qE '^[[:space:]]*minReplicas:[[:space:]]*2([[:space:]]|$)' "$FILE" \
   && grep -qE '^[[:space:]]*maxReplicas:[[:space:]]*5([[:space:]]|$)' "$FILE"; then
  echo "✅ File '$FILE' sets minReplicas: 2 and maxReplicas: 5"
  exit 0
else
  echo "❌ File '$FILE' should set minReplicas: 2 and maxReplicas: 5"
  exit 1
fi
