#!/bin/bash

# Validate the Widget CRD group/names/kind/scope.

if ! kubectl get crd widgets.example.com > /dev/null 2>&1; then
    echo "Error: CRD widgets.example.com does not exist"
    exit 1
fi

KIND=$(kubectl get crd widgets.example.com -o jsonpath='{.spec.names.kind}' 2> /dev/null)
PLURAL=$(kubectl get crd widgets.example.com -o jsonpath='{.spec.names.plural}' 2> /dev/null)
SING=$(kubectl get crd widgets.example.com -o jsonpath='{.spec.names.singular}' 2> /dev/null)
SHORT=$(kubectl get crd widgets.example.com -o jsonpath='{.spec.names.shortNames[*]}' 2> /dev/null)
SCOPE=$(kubectl get crd widgets.example.com -o jsonpath='{.spec.scope}' 2> /dev/null)

if [ "$KIND" != "Widget" ] || [ "$PLURAL" != "widgets" ] || [ "$SING" != "widget" ]; then
    echo "Error: CRD names are kind=$KIND plural=$PLURAL singular=$SING, expected Widget/widgets/widget"
    exit 1
fi
if ! printf '%s' "$SHORT" | grep -qw "wd"; then
    echo "Error: CRD shortNames do not include wd"
    exit 1
fi
if [ "$SCOPE" != "Namespaced" ]; then
    echo "Error: CRD scope is '$SCOPE', expected Namespaced"
    exit 1
fi

echo "Success: CRD widgets.example.com has the correct names and scope"
exit 0
