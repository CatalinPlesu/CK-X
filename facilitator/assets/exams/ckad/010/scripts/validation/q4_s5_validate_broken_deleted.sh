#!/bin/bash
# Check that no release is stuck in pending-install anymore, especially that
# internal-issue-report-daniel was deleted

NS=birch
RELEASE=internal-issue-report-daniel

if [ -z "$HOME" ]; then
  export HOME=/home/candidate
fi

PENDING=$(helm -n $NS ls -a -o json 2> /dev/null | jq '[.[] | select(.status=="pending-install")] | length')
DANIEL=$(helm -n $NS ls -a -o json 2> /dev/null | jq '[.[] | select(.name=="'$RELEASE'")] | length')

if [ "$PENDING" != "0" ]; then
  echo "❌ There is still a release stuck in pending-install in namespace '$NS':"
  helm -n $NS ls --pending 2> /dev/null
  exit 1
fi

if [ "$DANIEL" != "0" ]; then
  echo "❌ Broken release '$RELEASE' still exists in namespace '$NS'"
  exit 1
fi

echo "✅ No release stuck in pending-install, broken release '$RELEASE' is deleted"
exit 0
