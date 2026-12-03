#!/bin/bash

# Validate the RoleBinding
if ! kubectl get rolebinding silk-binding -n silk &> /dev/null; then
    echo "Error: RoleBinding 'silk-binding' missing in namespace 'silk'"
    exit 1
fi
ROLE_REF=$(kubectl get rolebinding silk-binding -n silk -o jsonpath='{.roleRef.name}' 2>/dev/null)
SUBJECT=$(kubectl get rolebinding silk-binding -n silk -o jsonpath='{.subjects[0].name}' 2>/dev/null)
if [ "$ROLE_REF" = "config-reader" ] && [ "$SUBJECT" = "silk-reader" ]; then
    echo "Success: RoleBinding binds 'silk-reader' to 'config-reader'"
    exit 0
else
    echo "Error: RoleBinding references incorrect (role: $ROLE_REF / subject: $SUBJECT)"
    exit 1
fi
