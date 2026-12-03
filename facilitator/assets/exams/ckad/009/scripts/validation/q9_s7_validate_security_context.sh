#!/bin/bash
# Check that the holy-api container SecurityContext sets allowPrivilegeEscalation: false
# and privileged: false

NS=pluto
DEPLOY=holy-api

ESCALATION=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.template.spec.containers[0].securityContext.allowPrivilegeEscalation}' 2> /dev/null)
PRIVILEGED=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.template.spec.containers[0].securityContext.privileged}' 2> /dev/null)

if [ "$ESCALATION" = "false" ] && [ "$PRIVILEGED" = "false" ]; then
  echo "✅ Container SecurityContext sets allowPrivilegeEscalation: false and privileged: false"
  exit 0
else
  echo "❌ Container SecurityContext should set allowPrivilegeEscalation: false and privileged: false (got allowPrivilegeEscalation: '${ESCALATION:-unset}', privileged: '${PRIVILEGED:-unset}')"
  exit 1
fi
