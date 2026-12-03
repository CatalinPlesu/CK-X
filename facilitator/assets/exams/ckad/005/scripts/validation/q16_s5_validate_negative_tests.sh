#!/bin/bash

# Validate BOTH negative tests: the API server must reject the broken Widgets.
# Exit code and error keyword are checked TOGETHER so an outage cannot false-pass.

# The CRD must exist for the negative tests to be meaningful (cluster-scoped: no -n)
if ! kubectl get crd widgets.q16.example.com &> /dev/null; then
    echo "Error: CRD widgets.q16.example.com not applied - negative tests cannot run"
    exit 1
fi

MISSING_OUT=$(kubectl apply -f /opt/course/16/invalid-missing.yaml -n q16 2>&1)
MISSING_RC=$?

ENUM_OUT=$(kubectl apply -f /opt/course/16/invalid-enum.yaml -n q16 2>&1)
ENUM_RC=$?

# Clean up anything a wrong schema might have accepted, without masking results
kubectl delete widget invalid-missing invalid-enum -n q16 --ignore-not-found=true &> /dev/null

if [ "$MISSING_RC" -eq 0 ]; then
    echo "Error: invalid-missing.yaml was ACCEPTED - schema does not require spec fields (output: $MISSING_OUT)"
    exit 1
fi

if [ "$ENUM_RC" -eq 0 ]; then
    echo "Error: invalid-enum.yaml was ACCEPTED - color enum not enforced (output: $ENUM_OUT)"
    exit 1
fi

# A cluster outage must not false-pass on exit codes alone
if echo "$MISSING_OUT $ENUM_OUT" | grep -qi 'connection to the server'; then
    echo "Error: cluster unreachable during negative tests (output: $MISSING_OUT $ENUM_OUT)"
    exit 1
fi

# Resource unknown (CRD terminating or stale discovery cache). These
# rejection forms are NOT schema enforcement - and the echoed file path
# would otherwise keyword-match the 'invalid'/'enum' greps below.
if echo "$MISSING_OUT $ENUM_OUT" | grep -qiE 'no matches for kind|unable to recognize|could not find the requested resource'; then
    echo "Error: Widget API not serving - CRD not properly applied (output: $MISSING_OUT $ENUM_OUT)"
    exit 1
fi

if ! echo "$MISSING_OUT" | grep -qiE 'required|invalid'; then
    echo "Error: invalid-missing.yaml rejection lacks a required/invalid error (output: $MISSING_OUT)"
    exit 1
fi

if ! echo "$ENUM_OUT" | grep -qiE 'invalid|unsupported value|enum|required'; then
    echo "Error: invalid-enum.yaml rejection lacks an invalid/enum error (output: $ENUM_OUT)"
    exit 1
fi

echo "Success: API server rejects missing-color and out-of-enum Widgets"
exit 0
