#!/bin/bash
# Check that /course/10/error.log contains the correct error logs

FILE=/course/10/error.log
EXPECTED="ERROR: upstream service unreachable"

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

if grep -qF "$EXPECTED" "$FILE"; then
  echo "✅ File '$FILE' contains the error logs"
  exit 0
else
  echo "❌ File '$FILE' should contain '$EXPECTED' (tip: kubectl logs --previous)"
  exit 1
fi
