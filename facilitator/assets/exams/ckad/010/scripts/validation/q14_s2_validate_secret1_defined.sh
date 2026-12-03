#!/bin/bash
# Check that Secret secret1 exists in willow with user=test and pass=pwd

NS=willow
SECRET=secret1

JSON=$(kubectl -n $NS get secret $SECRET -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ Secret '$SECRET' not found in namespace '$NS'"
  exit 1
fi

USER=$(echo "$JSON" | jq -r '.data.user // "" | @base64d' 2> /dev/null)
PASS=$(echo "$JSON" | jq -r '.data.pass // "" | @base64d' 2> /dev/null)

if [ "$USER" = "test" ] && [ "$PASS" = "pwd" ]; then
  echo "✅ Secret '$SECRET' exists in namespace '$NS' with user=test and pass=pwd"
  exit 0
else
  echo "❌ Secret '$SECRET' should exist in namespace '$NS' with keys user: test and pass: pwd (got user: '$USER', pass: '$PASS')"
  exit 1
fi
