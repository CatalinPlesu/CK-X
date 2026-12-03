#!/bin/bash

# Validate the fresh pod carries ZERO restarts - the fix really landed on a new pod

PODS=$(kubectl get pods -n capsize -l app=capsize-agent -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' 2>/dev/null)
if [ -z "$PODS" ]; then
    echo "Error: no capsize-agent pods found in namespace 'capsize'"
    exit 1
fi

TOTAL_RESTARTS=0
READY_PODS=0
for p in $PODS; do
    # Ignore pods that are on their way out - only live pods count
    DT=$(kubectl get pod "$p" -n capsize -o jsonpath='{.metadata.deletionTimestamp}' 2>/dev/null)
    [ -n "$DT" ] && continue

    COUNTS=$(kubectl get pod "$p" -n capsize -o jsonpath='{range .status.containerStatuses[*]}{.restartCount}{" "}{end}' 2>/dev/null)
    for n in $COUNTS; do
        case "$n" in
            ''|*[!0-9]*) n=0 ;;
        esac
        TOTAL_RESTARTS=$((TOTAL_RESTARTS + n))
    done

    READY=$(kubectl get pod "$p" -n capsize -o jsonpath='{.status.containerStatuses[0].ready}' 2>/dev/null)
    [ "$READY" = "true" ] && READY_PODS=$((READY_PODS + 1))
done

if [ "$TOTAL_RESTARTS" -eq 0 ] && [ "$READY_PODS" -ge 1 ]; then
    echo "Success: live pod(s) are Ready with 0 restarts"
    exit 0
else
    echo "Error: total restarts across live pods is $TOTAL_RESTARTS with $READY_PODS ready pod(s) (expected 0 restarts on a Ready pod)"
    exit 1
fi
