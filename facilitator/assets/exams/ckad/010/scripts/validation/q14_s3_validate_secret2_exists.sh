#!/bin/bash
# Check that Secret secret2 was created in willow from the provided file
# (it must not be created in any other namespace)

NS=willow
SECRET=secret2

JSON=$(kubectl -n $NS get secret $SECRET -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ Secret '$SECRET' not found in namespace '$NS'. Create it with kubectl -n $NS -f /course/14/secret2.yaml create"
  exit 1
fi

KEY=$(echo "$JSON" | jq -r '.data.key // "" | @base64d' 2> /dev/null)

if [ "$KEY" = "12345678" ]; then
  echo "✅ Secret '$SECRET' exists in namespace '$NS' with the key from secret2.yaml"
  exit 0
else
  echo "❌ Secret '$SECRET' in namespace '$NS' should contain key 'key' with value 12345678 (got: '$KEY')"
  exit 1
fi
