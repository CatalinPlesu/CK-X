#!/bin/bash
# Check that the Dockerfile has the ENV SUN_CIPHER_ID line

FILE=/course/11/image/Dockerfile
UUID=5b9c1065-e39d-4a43-a04a-e59bcea3e03f

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

if grep -q "ENV SUN_CIPHER_ID=$UUID" "$FILE"; then
  echo "✅ Dockerfile sets ENV SUN_CIPHER_ID=$UUID"
  exit 0
else
  echo "❌ Dockerfile should contain 'ENV SUN_CIPHER_ID=$UUID'"
  exit 1
fi
