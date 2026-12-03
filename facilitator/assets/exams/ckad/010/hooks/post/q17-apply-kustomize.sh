#!/bin/bash
# Question 17: the live state must already match the checked-in trees.
# Both are reachable as one.tea.local / two.tea.local via a NodePort host
# alias, and the 'current' rollouts must be settled before the exam starts.
set -e
kubectl apply -k /course/17/tea-one > /dev/null
kubectl apply -k /course/17/tea-two/prod > /dev/null
kubectl -n tea-one rollout status deployment/current --timeout=180s > /dev/null 2>&1
kubectl -n tea-two rollout status deployment/current --timeout=180s > /dev/null 2>&1

# --- Host aliases so the Services are reachable as one.tea.local/two.tea.local -

NODEIP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
if grep -q 'one.tea.local' /etc/hosts 2> /dev/null; then
    sed -i "s/^.*one.tea.local.*$/$NODEIP one.tea.local two.tea.local/" /etc/hosts
else
    echo "$NODEIP one.tea.local two.tea.local" >> /etc/hosts
fi
