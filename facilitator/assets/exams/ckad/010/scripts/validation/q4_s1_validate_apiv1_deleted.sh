#!/bin/bash
# Check that Helm release internal-issue-report-apiv1 is uninstalled from birch

NS=birch
RELEASE=internal-issue-report-apiv1

if [ -z "$HOME" ]; then
  export HOME=/home/candidate
fi

if helm -n $NS ls -a 2> /dev/null | grep -q "$RELEASE"; then
  echo "❌ Helm release '$RELEASE' is still present in namespace '$NS'"
  exit 1
fi

if helm -n $NS status "$RELEASE" > /dev/null 2>&1; then
  echo "❌ Helm release '$RELEASE' still exists in namespace '$NS'"
  exit 1
fi

echo "✅ Helm release '$RELEASE' is uninstalled"
exit 0
