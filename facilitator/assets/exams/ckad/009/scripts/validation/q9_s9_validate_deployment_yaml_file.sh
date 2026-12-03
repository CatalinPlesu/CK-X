#!/bin/bash
# Check that /course/9/holy-api-deployment.yaml exists

FILE=/course/9/holy-api-deployment.yaml

if [ -f "$FILE" ]; then
  echo "✅ File '$FILE' exists"
  exit 0
else
  echo "❌ File '$FILE' not found"
  exit 1
fi
