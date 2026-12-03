#!/bin/bash
# Check that /course/5/token contains the decoded token of neptune-secret-1

NS=neptune
SECRET=neptune-secret-1
FILE=/course/5/token

EXPECTED=$(kubectl -n $NS get secret $SECRET -o jsonpath='{.data.token}' 2> /dev/null | base64 -d 2> /dev/null | tr -d '\n\r')

if [ -z "$EXPECTED" ]; then
  echo "❌ Could not read token from Secret '$SECRET'"
  exit 1
fi

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

ACTUAL=$(tr -d '\n\r' < "$FILE")

if [ "$ACTUAL" = "$EXPECTED" ]; then
  echo "✅ File '$FILE' contains the correct token"
  exit 0
else
  echo "❌ File '$FILE' does not contain the decoded token of Secret '$SECRET'"
  exit 1
fi
