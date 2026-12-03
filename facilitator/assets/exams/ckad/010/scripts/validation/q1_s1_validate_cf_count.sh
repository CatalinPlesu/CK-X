#!/bin/bash
# Check that /course/1/cf-count contains the number of ConfigMaps with label
# purpose=cache in pine-project1 (14)

FILE=/course/1/cf-count

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

COUNT=$(tr -d '[:space:]' < "$FILE")

if [ "$COUNT" = "14" ]; then
  echo "✅ File '$FILE' contains the correct count 14"
  exit 0
else
  echo "❌ File '$FILE' should contain 14 ConfigMaps with label purpose=cache (got: '$COUNT')"
  exit 1
fi
