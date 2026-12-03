#!/bin/bash

# Validate the two widgets with correct sizes (w2 must default to 3).

if ! kubectl get widget w1 -n q20 > /dev/null 2>&1; then
    echo "Error: Widget w1 does not exist in namespace q20"
    exit 1
fi
if ! kubectl get widget w2 -n q20 > /dev/null 2>&1; then
    echo "Error: Widget w2 does not exist in namespace q20"
    exit 1
fi

S1=$(kubectl get widget w1 -n q20 -o jsonpath='{.spec.size}' 2> /dev/null)
S2=$(kubectl get widget w2 -n q20 -o jsonpath='{.spec.size}' 2> /dev/null)

if [ "$S1" != "5" ]; then
    echo "Error: w1 size is '$S1', expected 5"
    exit 1
fi
if [ "$S2" != "3" ]; then
    echo "Error: w2 size is '$S2', expected 3 via the schema default"
    exit 1
fi

echo "Success: w1 has size 5 and w2 defaulted to size 3"
exit 0
