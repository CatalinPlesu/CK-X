#!/bin/bash
# Check that /course/11/logs contains the SUN_CIPHER_ID from the container logs

FILE=/course/11/logs
UUID=5b9c1065-e39d-4a43-a04a-e59bcea3e03f

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

if grep -q "$UUID" "$FILE"; then
  echo "✅ File '$FILE' contains the UUID from the container logs"
  exit 0
else
  echo "❌ File '$FILE' should contain '$UUID' (tip: docker logs sun-cipher > $FILE)"
  exit 1
fi
