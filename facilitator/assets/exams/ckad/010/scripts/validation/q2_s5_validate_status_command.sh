#!/bin/bash
# Check that /course/2/pod1-status-command.sh is a working command that
# outputs the status of Pod pod1

NS=default
POD=pod1
FILE=/course/2/pod1-status-command.sh

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

# Wait for the Pod to report a phase so the comparison is stable
for i in $(seq 1 15); do
  PHASE=$(kubectl -n $NS get pod $POD -o jsonpath='{.status.phase}' 2> /dev/null)
  [ "$PHASE" = "Running" ] && break
  [ "$PHASE" = "Succeeded" ] && break
  sleep 2
done

if [ -z "$PHASE" ]; then
  echo "❌ Pod '$POD' not found in namespace '$NS'"
  exit 1
fi

OUTPUT=$(sh "$FILE" 2> /dev/null)

if [ -n "$OUTPUT" ] && echo "$OUTPUT" | grep -q "$PHASE"; then
  echo "✅ Command in '$FILE' outputs the Pod status (contains '$PHASE')"
  exit 0
else
  echo "❌ '$FILE' should output the status of Pod '$POD' (expected something containing '$PHASE', got: '${OUTPUT:-no output}')"
  exit 1
fi
