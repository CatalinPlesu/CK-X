#!/bin/bash
# Check that path /app2 of Ingress titan-ing routes to service app2 on port 8080

NS=titan
ING=titan-ing

RESULT=$(kubectl -n $NS get ingress $ING -o json 2> /dev/null | jq -r '[.spec.rules[]?.http.paths[]? | select(.path=="/app2" and .pathType=="Prefix" and .backend.service.name=="app2" and .backend.service.port.number==8080)] | length')

if [ "$RESULT" -ge 1 ] 2> /dev/null; then
  echo "✅ Path /app2 routes to service 'app2' on port 8080"
  exit 0
else
  echo "❌ Path /app2 should route (Prefix) to service 'app2' on port 8080"
  exit 1
fi
