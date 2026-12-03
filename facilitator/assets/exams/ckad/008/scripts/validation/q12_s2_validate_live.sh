#!/bin/bash

# Validate the live deployment carries the complete security context.

if ! kubectl get deployment lockdown -n q12 > /dev/null 2>&1; then
    echo "Error: Deployment lockdown does not exist in namespace q12"
    exit 1
fi

RU=$(kubectl get deployment lockdown -n q12 -o jsonpath='{.spec.template.spec.containers[0].securityContext.runAsUser}' 2> /dev/null)
RN=$(kubectl get deployment lockdown -n q12 -o jsonpath='{.spec.template.spec.containers[0].securityContext.runAsNonRoot}' 2> /dev/null)
DROPALL=$(kubectl get deployment lockdown -n q12 -o jsonpath='{.spec.template.spec.containers[0].securityContext.capabilities.drop[*]}' 2> /dev/null)
ADDNA=$(kubectl get deployment lockdown -n q12 -o jsonpath='{.spec.template.spec.containers[0].securityContext.capabilities.add[*]}' 2> /dev/null)
RO=$(kubectl get deployment lockdown -n q12 -o jsonpath='{.spec.template.spec.containers[0].securityContext.readOnlyRootFilesystem}' 2> /dev/null)
APE=$(kubectl get deployment lockdown -n q12 -o jsonpath='{.spec.template.spec.containers[0].securityContext.allowPrivilegeEscalation}' 2> /dev/null)

if [ "$RU" != "101" ]; then echo "Error: live runAsUser is '$RU', expected 101"; exit 1; fi
if [ "$RN" != "true" ]; then echo "Error: live runAsNonRoot is '$RN', expected true"; exit 1; fi
if ! printf '%s' "$DROPALL" | grep -qw "ALL"; then echo "Error: live capabilities.drop does not include ALL"; exit 1; fi
if ! printf '%s' "$ADDNA" | grep -qw "NET_ADMIN"; then echo "Error: live capabilities.add does not include NET_ADMIN"; exit 1; fi
if [ "$RO" != "true" ]; then echo "Error: live readOnlyRootFilesystem is '$RO', expected true"; exit 1; fi
if [ "$APE" != "false" ]; then echo "Error: live allowPrivilegeEscalation is '$APE', expected false"; exit 1; fi

echo "Success: lockdown runs with the full hardened security context"
exit 0
