# CKAD Comprehensive Lab - 3 (Dojo Daikokuten) - Answers

> Total: 132 points across 21 questions. Focus: Helm, Kustomize, RBAC,
> security contexts, network policies, and debugging non-trivial workloads.


---

### Question 1 | Multi-Stage Dockerfile + Non-Root Deploy

## Question 1: Multi-Stage Dockerfile + Non-Root Deploy

```bash
cat <<'EOF' > /opt/course/1/Dockerfile
FROM golang:1.21 AS builder
WORKDIR /src
COPY main.go .
RUN CGO_ENABLED=0 go build -o fortune-app main.go .

FROM alpine:3.19
RUN addgroup -S app && adduser -S app -G app -u 10001
USER app
WORKDIR /app
COPY --from=builder /src/fortune-app .
CMD ["./fortune-app"]
EOF

cd /opt/course/1
docker build -t localhost:5000/fortune-app:v1 .
docker push localhost:5000/fortune-app:v1

kubectl create deployment fortune-app \
  --image=localhost:5000/fortune-app:v1 \
  --replicas=2 \
  -n fortune
```

---

### Question 2 | Job with Init Container + Retry Policy

## Question 2: Job with Init Container + Retry Policy

```bash
cat <<'EOF' > /opt/course/2/job.yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: gold-miner
  namespace: gold
spec:
  backoffLimit: 3
  activeDeadlineSeconds: 60
  template:
    spec:
      restartPolicy: Never
      initContainers:
      - name: setup
        image: busybox
        command: ["sh", "-c", "echo init-done"]
      containers:
      - name: miner
        image: busybox
        command: ["sleep", "5"]
EOF
kubectl apply -f /opt/course/2/job.yaml
```

---

### Question 3 | CronJob with Concurrency Control

## Question 3: CronJob with Concurrency Control

```bash
kubectl create cronjob treasure-backup \
  --image=busybox \
  --schedule="*/5 * * * *" \
  -n treasure \
  --dry-run=client -o yaml > /opt/course/3/cronjob.yaml
```

Then edit `/opt/course/3/cronjob.yaml` and add under `spec`:

```yaml
spec:
  concurrencyPolicy: Forbid
  startingDeadlineSeconds: 30
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 1
  jobTemplate:
    spec:
      template:
        spec:
          containers:
          - name: treasure-backup
            image: busybox
            command: ["sh", "-c", "echo backup"]
          restartPolicy: OnFailure
```

```bash
kubectl apply -f /opt/course/3/cronjob.yaml
```

---

### Question 4 | Sidecar Adapter Pattern with emptyDir

## Question 4: Sidecar Adapter Pattern with emptyDir

```bash
cat <<'EOF' > /opt/course/4/pod.yaml
apiVersion: v1
kind: Pod
metadata:
  name: harvest-web
  namespace: harvest
spec:
  volumes:
  - name: shared-logs
    emptyDir: {}
  containers:
  - name: main
    image: nginx:1.24
    volumeMounts:
    - name: shared-logs
      mountPath: /var/log/nginx
  - name: adapter
    image: busybox
    command: ["sh", "-c", "tail -f /logs/access.log | sed 's/^/LOG: /'"]
    volumeMounts:
    - name: shared-logs
      mountPath: /logs
EOF
kubectl apply -f /opt/course/4/pod.yaml
```

---

### Question 5 | Helm Install with Custom Values

## Question 5: Helm Install with Custom Values

```bash
cat <<'EOF' > /opt/course/5/values.yaml
replicaCount: 3
service:
  type: ClusterIP
EOF

helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update
helm install wealth-web bitnami/nginx -n wealth -f /opt/course/5/values.yaml
```

---

### Question 6 | Helm Rollback to a Specific Revision

## Question 6: Helm Rollback to a Specific Revision

```bash
helm history bounty-app -n bounty
helm rollback bounty-app 1 -n bounty
```

Verify the deployment is back to 1 replica:

```bash
helm list -n bounty
kubectl get deploy -n bounty -l app.kubernetes.io/instance=bounty-app
```

---

### Question 7 | Helm Chart from Scratch + Install

## Question 7: Helm Chart from Scratch + Install

```bash
helm create /opt/course/7/my-app
```

Edit `/opt/course/7/my-app/values.yaml`:

```yaml
replicaCount: 2
image:
  repository: nginx
  tag: alpine
service:
  type: NodePort
```

```bash
helm install abundance-app /opt/course/7/my-app -n abundance
```

---

### Question 8 | Kustomize Overlay with Patches

## Question 8: Kustomize Overlay with Patches

```bash
mkdir -p /opt/course/8/prod
cat <<'EOF' > /opt/course/8/prod/kustomization.yaml
resources:
- ../base
commonLabels:
  env: prod
patches:
- patch: |-
    apiVersion: apps/v1
    kind: Deployment
    metadata:
      name: my-app
    spec:
      replicas: 4
      template:
        spec:
          containers:
          - name: app
            image: nginx:1.27
EOF

kubectl kustomize /opt/course/8/prod
kubectl apply -k /opt/course/8/prod -n grain
```

Note: newer kustomize versions prefer `labels: - pairs: {env: prod}` over the
deprecated `commonLabels`; both produce the required pod label.

---

### Question 9 | Kustomize ConfigMap + Secret Generators

## Question 9: Kustomize ConfigMap + Secret Generators

```bash
cat <<'EOF' > /opt/course/9/kustomization.yaml
nameSuffix: -prod
configMapGenerator:
- name: app-config
  literals:
  - app.properties=color=blue
secretGenerator:
- name: app-secret
  literals:
  - password=coinsecret
EOF

kubectl kustomize /opt/course/9
kubectl apply -k /opt/course/9 -n coin
```

---

### Question 10 | Rolling Update Strategy

## Question 10: Rolling Update Strategy

```bash
kubectl patch deployment prosperity-app -n prosperity -p '
spec:
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
'

kubectl set image deployment/prosperity-app nginx=nginx:1.26 -n prosperity
kubectl rollout status deployment/prosperity-app -n prosperity
```

---

### Question 11 | Debug a CrashLoopBackOff Pod

## Question 11: Debug a CrashLoopBackOff Pod

```bash
kubectl describe pod vault-pod -n vault
kubectl logs vault-pod -n vault --previous
```

The command contains a typo (`sleeeep`).
Recreate the pod with a valid command:

```bash
kubectl delete pod vault-pod -n vault
cat <<'EOF' | kubectl apply -f -
apiVersion: v1
kind: Pod
metadata:
  name: vault-pod
  namespace: vault
spec:
  containers:
  - name: main
    image: busybox
    command: ["sh", "-c", "sleep 3600"]
EOF
```

---

### Question 12 | Liveness, Readiness, and Startup Probes

## Question 12: Liveness, Readiness, and Startup Probes

```bash
cat <<'EOF' > /opt/course/12/pod.yaml
apiVersion: v1
kind: Pod
metadata:
  name: mint-app
  namespace: mint
spec:
  containers:
  - name: main
    image: nginx:1.24
    livenessProbe:
      httpGet:
        path: /
        port: 80
    readinessProbe:
      httpGet:
        path: /
        port: 80
    startupProbe:
      httpGet:
        path: /
        port: 80
      failureThreshold: 30
EOF
kubectl apply -f /opt/course/12/pod.yaml
```

---

### Question 13 | Ephemeral Container Debugging

## Question 13: Ephemeral Container Debugging

```bash
# Attach an ephemeral busybox container and run the DNS query.
kubectl debug silver-app --image=busybox -n silver -- nslookup kubernetes.default.svc.cluster.local

# The command output lands in the ephemeral container's logs, not the terminal.
sleep 2
DEBUG_CONTAINER=$(kubectl get pod silver-app -n silver -o jsonpath='{.spec.ephemeralContainers[-1].name}')
kubectl logs silver-app -n silver -c "$DEBUG_CONTAINER" > /opt/course/13/dns.txt
```

---

### Question 14 | RBAC: ServiceAccount, Role, RoleBinding

## Question 14: RBAC: ServiceAccount, Role, RoleBinding

```bash
kubectl create serviceaccount silk-reader -n silk
kubectl create role config-reader --verb=get,list,watch --resource=configmaps,secrets -n silk
kubectl create rolebinding silk-binding --role=config-reader --serviceaccount=silk:silk-reader -n silk
```

---

### Question 15 | Security Context: seccomp + Capabilities + Non-Root

## Question 15: Security Context: seccomp + Capabilities + Non-Root

```bash
cat <<'EOF' > /opt/course/15/pod.yaml
apiVersion: v1
kind: Pod
metadata:
  name: jewel-pod
  namespace: jewel
spec:
  containers:
  - name: main
    image: nginx
    securityContext:
      runAsNonRoot: true
      runAsUser: 1000
      allowPrivilegeEscalation: false
      capabilities:
        drop: ["ALL"]
        add: ["NET_BIND_SERVICE"]
      seccompProfile:
        type: RuntimeDefault
EOF
kubectl apply -f /opt/course/15/pod.yaml
```

---

### Question 16 | Secret Mount + Projected ServiceAccount Token

## Question 16: Secret Mount + Projected ServiceAccount Token

```bash
kubectl create secret generic crown-cred -n crown --from-literal=token=supersecret

cat <<'EOF' > /opt/course/16/pod.yaml
apiVersion: v1
kind: Pod
metadata:
  name: crown-app
  namespace: crown
spec:
  volumes:
  - name: creds
    secret:
      secretName: crown-cred
  - name: token
    projected:
      sources:
      - serviceAccountToken:
          path: token
          audience: crown-aud
  containers:
  - name: main
    image: nginx
    volumeMounts:
    - name: creds
      mountPath: /etc/creds
      readOnly: true
    - name: token
      mountPath: /var/run/secrets/tokens
EOF
kubectl apply -f /opt/course/16/pod.yaml
```

---

### Question 17 | LimitRange + ResourceQuota

## Question 17: LimitRange + ResourceQuota

```bash
cat <<'EOF' > /opt/course/17/quota.yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: throne-limits
  namespace: throne
spec:
  limits:
  - default:
      cpu: 500m
    defaultRequest:
      cpu: 200m
    type: Container
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: throne-quota
  namespace: throne
spec:
  hard:
    pods: "4"
EOF
kubectl apply -f /opt/course/17/quota.yaml
```

---

### Question 18 | NetworkPolicy Default Deny + Ingress Allow

## Question 18: NetworkPolicy Default Deny + Ingress Allow

```bash
cat <<'EOF' > /opt/course/18/netpol.yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny
  namespace: merchant
spec:
  podSelector: {}
  policyTypes:
  - Ingress
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-api
  namespace: merchant
spec:
  podSelector:
    matchLabels:
      app: api
  policyTypes:
  - Ingress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: web
    ports:
    - protocol: TCP
      port: 80
EOF
kubectl apply -f /opt/course/18/netpol.yaml
```

---

### Question 19 | NetworkPolicy Egress with ipBlock

## Question 19: NetworkPolicy Egress with ipBlock

```bash
cat <<'EOF' > /opt/course/19/netpol.yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: ledger-egress
  namespace: ledger
spec:
  podSelector:
    matchLabels:
      app: ledger
  policyTypes:
  - Egress
  egress:
  - to:
    - ipBlock:
        cidr: 10.0.0.0/8
        except:
        - 10.0.0.0/16
EOF
kubectl apply -f /opt/course/19/netpol.yaml
```

---

### Question 20 | Ingress with Path-Based Routing

## Question 20: Ingress with Path-Based Routing

```bash
cat <<'EOF' > /opt/course/20/ingress.yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: purse-ing
  namespace: purse
spec:
  rules:
  - host: purse.example.com
    http:
      paths:
      - path: /api
        pathType: Prefix
        backend:
          service:
            name: api-svc
            port:
              number: 8080
      - path: /web
        pathType: Prefix
        backend:
          service:
            name: web-svc
            port:
              number: 80
EOF
kubectl apply -f /opt/course/20/ingress.yaml
```

---

### Question 21 | Headless Service + DNS SRV Lookup

## Question 21: Headless Service + DNS SRV Lookup

```bash
cat <<'EOF' > /opt/course/21/headless.yaml
apiVersion: v1
kind: Service
metadata:
  name: savings-headless
  namespace: savings
spec:
  clusterIP: None
  selector:
    app: savings-api
  ports:
  - port: 80
    targetPort: 80
EOF
kubectl apply -f /opt/course/21/headless.yaml

kubectl run dns-test --image=busybox -n savings --restart=Never -- sleep 3600
kubectl wait --for=condition=Ready pod/dns-test -n savings --timeout=60s
kubectl exec dns-test -n savings -- \
  nslookup -type=SRV savings-headless.savings.svc.cluster.local > /opt/course/21/srv.txt 2>&1
```
