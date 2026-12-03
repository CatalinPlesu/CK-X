#!/bin/bash
# Check that the logger-con sidecar mounts the cleaner log directory and
# tails cleaner.log

FILE=/course/16/cleaner-new.yaml

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

MOUNT_OK=$(grep -A12 'name: logger-con' "$FILE" | grep -cE 'mountPath:[[:space:]]*/var/log/cleaner')
TAIL_OK=$(grep -cE 'tail[[:space:]]+-f[[:space:]]+/var/log/cleaner/cleaner.log' "$FILE")

if [ "$MOUNT_OK" -ge 1 ] && [ "$TAIL_OK" -ge 1 ]; then
  echo "✅ Sidecar 'logger-con' mounts /var/log/cleaner and tails cleaner.log"
  exit 0
else
  echo "❌ Sidecar 'logger-con' should mount /var/log/cleaner and tail /var/log/cleaner/cleaner.log (mount ok: $MOUNT_OK, tail ok: $TAIL_OK)"
  exit 1
fi
