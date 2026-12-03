#!/bin/bash
# Check that /course/16/cleaner-new.yaml exists

FILE=/course/16/cleaner-new.yaml

if [ -f "$FILE" ]; then
  echo "✅ File '$FILE' exists"
  exit 0
else
  echo "❌ File '$FILE' not found"
  exit 1
fi
