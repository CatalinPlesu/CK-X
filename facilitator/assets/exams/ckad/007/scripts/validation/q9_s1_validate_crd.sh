#!/bin/bash

# Validate the CRD identity (cluster-scoped: NO -n flag here):
# group/kind/plural/singular/shortName wd/scope/v1 served+stored + Established
CRD=widgets.q09.exam.example.com
if ! kubectl get crd "$CRD" &> /dev/null; then
    echo "Error: CRD 'widgets.q09.exam.example.com' is not applied (not found)"
    exit 1
fi

GROUP=$(kubectl get crd "$CRD" -o jsonpath='{.spec.group}' 2>/dev/null)
PLURAL=$(kubectl get crd "$CRD" -o jsonpath='{.spec.names.plural}' 2>/dev/null)
SINGULAR=$(kubectl get crd "$CRD" -o jsonpath='{.spec.names.singular}' 2>/dev/null)
KIND=$(kubectl get crd "$CRD" -o jsonpath='{.spec.names.kind}' 2>/dev/null)
SCOPE=$(kubectl get crd "$CRD" -o jsonpath='{.spec.scope}' 2>/dev/null)
SHORT=$(kubectl get crd "$CRD" -o jsonpath='{.spec.names.shortNames[*]}' 2>/dev/null)
VNAME=$(kubectl get crd "$CRD" -o jsonpath='{.spec.versions[0].name}' 2>/dev/null)
SERVED=$(kubectl get crd "$CRD" -o jsonpath='{.spec.versions[0].served}' 2>/dev/null)
STORAGE=$(kubectl get crd "$CRD" -o jsonpath='{.spec.versions[0].storage}' 2>/dev/null)
ESTABLISHED=$(kubectl get crd "$CRD" -o jsonpath='{.status.conditions[?(@.type=="Established")].status}' 2>/dev/null)

if [ "$GROUP" = "q09.exam.example.com" ] && [ "$PLURAL" = "widgets" ] \
   && [ "$SINGULAR" = "widget" ] && [ "$KIND" = "Widget" ] \
   && [ "$SCOPE" = "Namespaced" ] && [[ " $SHORT " == *" wd "* ]] \
   && [ "$VNAME" = "v1" ] && [ "$SERVED" = "true" ] && [ "$STORAGE" = "true" ] \
   && [ "$ESTABLISHED" = "True" ]; then
    echo "Success: CRD widgets.q09.exam.example.com correct (group q09.exam.example.com, kind Widget, names widgets/widget/wd, scope Namespaced, v1 served+stored, Established=True)"
    exit 0
else
    echo "Error: CRD identity wrong - group '$GROUP' (want q09.exam.example.com), plural '$PLURAL' (want widgets), singular '$SINGULAR' (want widget), kind '$KIND' (want Widget), scope '$SCOPE' (want Namespaced), shortNames '$SHORT' (want wd), version '$VNAME' served=$SERVED storage=$STORAGE (want v1 true true), Established=$ESTABLISHED (want True)"
    exit 1
fi
