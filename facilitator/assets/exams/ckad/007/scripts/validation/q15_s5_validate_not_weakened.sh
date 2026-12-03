#!/bin/bash

# NOT-WEAKENED check: the original hardening must still be in place - and no
# privileged escalation snuck in. runAsUser/runAsNonRoot may sit on the pod or
# the container securityContext; readOnlyRootFilesystem must be on the container.
# The hardening alone is the SEEDED state, so the pod must also actually serve
# /state on 8080 - only the real fix (writable /tmp, httpd on 8080) gets there.

RUN_USER=$(kubectl get deployment locked -n q15 -o jsonpath='{.spec.template.spec.containers[*].securityContext.runAsUser}' 2>/dev/null)
if [ -z "$RUN_USER" ]; then
    RUN_USER=$(kubectl get deployment locked -n q15 -o jsonpath='{.spec.template.spec.securityContext.runAsUser}' 2>/dev/null)
fi

NON_ROOT=$(kubectl get deployment locked -n q15 -o jsonpath='{.spec.template.spec.containers[*].securityContext.runAsNonRoot}' 2>/dev/null)
if [ -z "$NON_ROOT" ]; then
    NON_ROOT=$(kubectl get deployment locked -n q15 -o jsonpath='{.spec.template.spec.securityContext.runAsNonRoot}' 2>/dev/null)
fi

RO_FS=$(kubectl get deployment locked -n q15 -o jsonpath='{.spec.template.spec.containers[*].securityContext.readOnlyRootFilesystem}' 2>/dev/null)
PRIV=$(kubectl get deployment locked -n q15 -o jsonpath='{.spec.template.spec.containers[*].securityContext.privileged}' 2>/dev/null)

FAIL=""
[ "$RUN_USER" = "1000" ] || FAIL="$FAIL runAsUser=$RUN_USER (want 1000);"
printf '%s' "$NON_ROOT" | grep -qw 'true' || FAIL="$FAIL runAsNonRoot=$NON_ROOT (want true);"
printf '%s' "$RO_FS" | grep -qw 'true' || FAIL="$FAIL readOnlyRootFilesystem=$RO_FS (want true);"
printf '%s' "$PRIV" | grep -qw 'true' && FAIL="$FAIL privileged=true (must not be);"

# Evidence of the actual fix: the pod must serve /state on 8080. The seeded
# deployment crash-loops before httpd ever starts, so this cannot pass until
# the fault is repaired without weakening the securityContext.
SERVING=""
for i in $(seq 1 10); do
    BODY=$(kubectl -n q15 exec deploy/locked -- wget -q -O- -T 3 http://127.0.0.1:8080/state 2>/dev/null) || { sleep 3; continue; }
    if printf '%s' "$BODY" | grep -q 'ok'; then
        SERVING=1
        break
    fi
    sleep 3
done

if [ -z "$FAIL" ] && [ -n "$SERVING" ]; then
    echo "Success: hardening intact (runAsUser 1000, runAsNonRoot true, readOnlyRootFilesystem true, not privileged) and the pod serves /state on 8080"
    exit 0
fi

if [ -n "$FAIL" ]; then
    echo "Error: the original hardening was weakened:$FAIL"
    exit 1
fi

echo "Error: hardening kept but the pod is not Running/serving /state on 8080 - fix the fault itself (writable /tmp via emptyDir, httpd on port 8080)"
exit 1
