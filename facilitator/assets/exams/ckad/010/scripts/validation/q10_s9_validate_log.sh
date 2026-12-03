#!/bin/bash
# Check that /course/10/service_test.log contains the Pod logs showing the
# request that hit the Service

FILE=/course/10/service_test.log

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

if grep -q 'GET /' "$FILE" && grep -qE '"[[:space:]]*200[[:space:]]' "$FILE"; then
  echo "✅ File '$FILE' contains the Pod access log with the GET request"
  exit 0
else
  echo "❌ File '$FILE' should contain the Pod logs showing the request against the Service (a GET / line with status 200)"
  exit 1
fi
