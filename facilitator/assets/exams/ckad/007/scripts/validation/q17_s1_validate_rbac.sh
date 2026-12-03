#!/bin/bash

# Validate the RBAC setup is effective for system:serviceaccount:q17:reader:
# get+list configmaps allowed, delete configmaps and get secrets denied.
# kubectl auth can-i exits 1 on a 'no' answer, so outputs are captured, not tested.

AS="system:serviceaccount:q17:reader"

CAN_GET=$(kubectl auth can-i --as=$AS -n q17 get configmaps 2>/dev/null) || true
CAN_LIST=$(kubectl auth can-i --as=$AS -n q17 list configmaps 2>/dev/null) || true
CAN_DELETE=$(kubectl auth can-i --as=$AS -n q17 delete configmaps 2>/dev/null) || true
CAN_SECRETS=$(kubectl auth can-i --as=$AS -n q17 get secrets 2>/dev/null) || true

FAIL=""
[ "$CAN_GET" = "yes" ] || FAIL="$FAIL get-configmaps=$CAN_GET (want yes);"
[ "$CAN_LIST" = "yes" ] || FAIL="$FAIL list-configmaps=$CAN_LIST (want yes);"
[ "$CAN_DELETE" = "no" ] || FAIL="$FAIL delete-configmaps=$CAN_DELETE (want no);"
[ "$CAN_SECRETS" = "no" ] || FAIL="$FAIL get-secrets=$CAN_SECRETS (want no);"

if [ -z "$FAIL" ]; then
    echo "Success: RBAC is least-privilege (get/list configmaps yes, delete configmaps no, get secrets no)"
    exit 0
else
    echo "Error: RBAC is not as requested:$FAIL (check ServiceAccount reader, Role cm-reader and RoleBinding cm-reader-binding)"
    exit 1
fi
