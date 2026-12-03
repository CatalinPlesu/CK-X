#!/bin/bash

# Validate BOTH server-side dry-run rejections: a Widget with size 11 and a
# Widget with color purple must each be REJECTED by the API server, and
# nothing may be persisted (no probe Widget may exist afterwards).
# Exit code and error keyword are checked TOGETHER so an outage cannot
# false-pass.

CRD=widgets.q09.exam.example.com
if ! kubectl get crd "$CRD" &> /dev/null; then
    echo "Error: CRD widgets.q09.exam.example.com not applied - dry-run checks cannot run"
    exit 1
fi

for f in /opt/course/9/.probes/probe-size.yaml /opt/course/9/.probes/probe-color.yaml; do
    if [ ! -f "$f" ]; then
        echo "Error: probe manifest $f is missing (setup did not run?)"
        exit 1
    fi
done

SIZE_OUT=$(kubectl apply --dry-run=server -f /opt/course/9/.probes/probe-size.yaml 2>&1)
SIZE_RC=$?

COLOR_OUT=$(kubectl apply --dry-run=server -f /opt/course/9/.probes/probe-color.yaml 2>&1)
COLOR_RC=$?

# Prove nothing was persisted (by the dry-runs, or left over from a
# wrongly permissive schema in an earlier attempt)
if kubectl get widget probe-size -n q09 &> /dev/null; then
    echo "Error: Widget probe-size EXISTS in q09 - the size maximum is not enforced"
    exit 1
fi
if kubectl get widget probe-color -n q09 &> /dev/null; then
    echo "Error: Widget probe-color EXISTS in q09 - the color enum is not enforced"
    exit 1
fi

if [ "$SIZE_RC" -eq 0 ] || [ "$COLOR_RC" -eq 0 ]; then
    echo "Error: API server ACCEPTED an invalid Widget - size probe rc=$SIZE_RC ('$SIZE_OUT'), color probe rc=$COLOR_RC ('$COLOR_OUT')"
    exit 1
fi

# A cluster outage must not false-pass on exit codes alone
if echo "$SIZE_OUT $COLOR_OUT" | grep -qi 'connection to the server'; then
    echo "Error: cluster unreachable during dry-run checks (output: $SIZE_OUT $COLOR_OUT)"
    exit 1
fi

# Resource unknown (CRD terminating or stale discovery) is NOT schema
# enforcement, and the echoed probe paths would keyword-match the greps below
if echo "$SIZE_OUT $COLOR_OUT" | grep -qiE 'no matches for kind|unable to recognize|could not find the requested resource'; then
    echo "Error: Widget API not serving - CRD not properly applied (output: $SIZE_OUT $COLOR_OUT)"
    exit 1
fi

if ! echo "$SIZE_OUT" | grep -qiE 'maximum|less than or equal|invalid|must be'; then
    echo "Error: size probe rejection lacks a maximum/invalid error (output: $SIZE_OUT)"
    exit 1
fi

if ! echo "$COLOR_OUT" | grep -qiE 'unsupported value|supported values|enum|invalid'; then
    echo "Error: color probe rejection lacks an unsupported-value/enum error (output: $COLOR_OUT)"
    exit 1
fi

echo "Success: API server rejects size 11 and color purple on server-side dry-run; nothing was persisted"
exit 0
