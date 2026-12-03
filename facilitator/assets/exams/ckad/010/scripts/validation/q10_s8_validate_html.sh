#!/bin/bash
# Check that /course/10/service_test.html contains the nginx response from
# the Service

FILE=/course/10/service_test.html

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

if grep -qi "welcome to nginx" "$FILE"; then
  echo "✅ File '$FILE' contains the nginx response"
  exit 0
else
  echo "❌ File '$FILE' should contain the nginx response from curling the Service"
  exit 1
fi
