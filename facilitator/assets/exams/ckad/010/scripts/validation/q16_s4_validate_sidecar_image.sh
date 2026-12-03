#!/bin/bash
# Check that the logger-con sidecar uses image busybox:1

FILE=/course/16/cleaner-new.yaml

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

IMAGE_OK=$(grep -A8 'name: logger-con' "$FILE" | grep -cE 'image:[[:space:]]*busybox:1')

if [ "$IMAGE_OK" -ge 1 ]; then
  echo "✅ Sidecar 'logger-con' uses image busybox:1"
  exit 0
else
  echo "❌ Sidecar 'logger-con' should use image busybox:1"
  exit 1
fi
