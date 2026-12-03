#!/bin/bash
# Check that logger-con in /course/16/cleaner-new.yaml is defined under
# initContainers with restartPolicy Always

FILE=/course/16/cleaner-new.yaml

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

# Extract the initContainers section of the pod template
TMP=$(mktemp)
awk '/initContainers:/{f=1} /^[[:space:]]*containers:/{f=0} f' "$FILE" > "$TMP"

IN_INIT=$(grep -c 'name: logger-con' "$TMP")
RESTART_OK=$(grep -A8 'name: logger-con' "$TMP" | grep -cE 'restartPolicy:[[:space:]]*Always')
rm -f "$TMP"

if [ "$IN_INIT" -ge 1 ] && [ "$RESTART_OK" -ge 1 ]; then
  echo "✅ 'logger-con' is defined under initContainers with restartPolicy Always"
  exit 0
else
  echo "❌ 'logger-con' should be added under initContainers with restartPolicy: Always (in init section: $IN_INIT, restartPolicy ok: $RESTART_OK)"
  exit 1
fi
