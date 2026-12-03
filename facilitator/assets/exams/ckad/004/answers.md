# CKAD Targeted Lab - 4 (Forge) - Answers

> Total: 105 points across 14 questions. Focused drill on the ckad-003 result
> gaps: Dockerfile builds (3), observability/debugging (3), kustomize (3),
> network policies and headless services (2), security context and projected
> tokens (2), helm rollback through history (1). Strong areas of the previous
> run (jobs, cronjobs, rolling updates, RBAC, ingress, quotas) are
> deliberately excluded.


---

### Question 1 | Multi-Stage Dockerfile + Non-Root Registry Deploy

## Question 1: Multi-Stage Dockerfile + Non-Root Registry Deploy

```bash
cat <<'EOF' > /opt/course/1/Dockerfile
FROM golang:1.21 AS builder
WORKDIR /src
COPY main.go go.mod ./
RUN CGO_ENABLED=0 go build -o forge-server .

FROM alpine:3.19
RUN addgroup -S app && adduser -S app -G app -u 10001
USER app
WORKDIR /app
COPY --from=builder /src/forge-server .
CMD ["./forge-server"]
EOF

cd /opt/course/1
docker build -t localhost:5000/forge-server:v1 .
docker push localhost:5000/forge-server:v1

kubectl create deployment forge-app \
  --image=localhost:5000/forge-server:v1 \
  --replicas=2 \
  -n forge
kubectl -n forge rollout status deployment/forge-app --timeout=180s
```

The USER directive is what this drill is about: without it the container runs
as uid 0 and the grader fails the whole non-root check.

---

### Question 2 | NetworkPolicy Default Deny + Allow

## Question 2: NetworkPolicy Default Deny + Allow

```bash
cat <<'EOF' | kubectl apply -n anvil -f -
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-ingress
spec:
  podSelector: {}
  policyTypes:
  - Ingress
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-client-to-api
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
          app: client
    ports:
    - protocol: TCP
      port: 80
EOF

# prove it end to end
kubectl exec net-client -n anvil -- wget -q -T 5 -O /dev/null http://api-svc
```

The default-deny is a SEPARATE policy with an empty podSelector {} - adding
rules to a single allow policy is not the same thing and does not block
everything else.

---

### Question 3 | Repair a Broken Dockerfile

## Question 3: Repair a Broken Dockerfile

```bash
cat <<'EOF' > /opt/course/3/Dockerfile
FROM golang:1.21 AS builder
WORKDIR /src
COPY main.go go.mod ./
RUN CGO_ENABLED=0 go build -o forge-cli .

FROM alpine:3.19
RUN addgroup -S app && adduser -S app -G app -u 10001
USER app
WORKDIR /app
COPY --from=builder /src/forge-cli .
CMD ["./forge-cli"]
EOF

cd /opt/course/3
docker build -t localhost:5000/forge-cli:v1 .
docker push localhost:5000/forge-cli:v1

# prove it
docker run --rm localhost:5000/forge-cli:v1
docker run --rm --entrypoint id localhost:5000/forge-cli:v1
```

Why the original was bad: one stage means the ~800MB Go toolchain ships inside
the final image, everything runs as uid 0, and any source change rebuilds every
layer. The repair splits build and runtime, adds a non-root user, and only
copies the finished binary into alpine.

---

### Question 4 | Debug and Fix a CrashLoopBackOff

## Question 4: Debug and Fix a CrashLoopBackOff

```bash
# diagnose: the container keeps exiting, so look at the previous logs
kubectl describe pod quench-agent -n quench
kubectl logs quench-agent -n quench --previous
# -> "slep: not found"  ... a typo in the command

# fix: export the manifest, correct it, replace the pod
kubectl get pod quench-agent -n quench -o yaml > /opt/course/4/fix.yaml
vim /opt/course/4/fix.yaml        # change "slep 3600" to "sleep 3600",
                                 # and remove the status/live fields if editing the export
kubectl delete pod quench-agent -n quench
kubectl apply -f /opt/course/4/fix.yaml

# verify the fix landed
kubectl get pod quench-agent -n quench -w
```

Writing a fresh minimal manifest is safer than editing a `kubectl get -o yaml`
export, which carries status and defaults that confuse apply. The 003 mistake
was stopping after the diagnosis: always finish with a Running, 0-restart pod.

---

### Question 5 | Kustomize ConfigMap + Secret Generators

## Question 5: Kustomize ConfigMap + Secret Generators

```bash
cat <<'EOF' > /opt/course/5/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: temper
configMapGenerator:
- name: forge-config
  files:
  - app.properties
secretGenerator:
- name: forge-secret
  literals:
  - password=forgepass
  - token=forgetok
EOF

kubectl apply -k /opt/course/5

# see what got generated
kubectl get configmaps,secrets -n temper
```

configMapGenerator/secretGenerator append a content hash to the name
(forge-config-7d8k4c2f6b). That is correct kustomize behavior - the grader
accepts any hash. `kubectl apply -k` is the whole question; creating the
objects with `kubectl create configmap` scores nothing here.

---

### Question 6 | Dockerfile ARG/ENV + Registry Job

## Question 6: Dockerfile ARG/ENV + Registry Job

```bash
cat <<'EOF' > /opt/course/6/Dockerfile
FROM golang:1.21 AS builder
WORKDIR /src
COPY main.go go.mod ./
RUN CGO_ENABLED=0 go build -o forge-report .

FROM alpine:3.19
ARG APP_VERSION=v1.7
ENV APP_VERSION=${APP_VERSION}
USER 10001
WORKDIR /app
COPY --from=builder /src/forge-report .
CMD ["./forge-report"]
EOF

cd /opt/course/6
docker build -t localhost:5000/forge-report:v1.7 .
docker push localhost:5000/forge-report:v1.7

# the cluster proves the env var is baked in: the Job prints it and exits
kubectl create job version-check -n kiln --image=localhost:5000/forge-report:v1.7
kubectl wait --for=condition=complete job/version-check -n kiln --timeout=120s
kubectl logs job/version-check -n kiln
```

ARG is a build-time knob; ENV is what the running process sees. Wiring
`ENV APP_VERSION=${APP_VERSION}` is the standard way to turn one into the
other, and lets `docker build --build-arg APP_VERSION=v2.0` re-bake the image
without editing the Dockerfile.

---

### Question 7 | Ephemeral Container Debugging

## Question 7: Ephemeral Container Debugging

```bash
# Run the lookup in the ephemeral container (no --attach: the lookup finishes
# in milliseconds, before an attach could stream anything)
kubectl debug bellows-app -n bellows --image=busybox -- nslookup kubernetes.default.svc.cluster.local

# The output lives in the EPHEMERAL CONTAINER'S LOGS. Find its name and
# redirect to the answer file:
kubectl get pod bellows-app -n bellows -o jsonpath='{.spec.ephemeralContainers[0].name}'
kubectl logs bellows-app -n bellows -c <ephemeral-name> > /opt/course/7/dns.txt
```

The trap (this cost you Q13 last time): ephemeral container output goes to
its LOGS, not your terminal. A plain `> file` on the kubectl debug line
captures kubectl's own messages. Attach usually misses the output entirely
because the lookup exits before the attach starts - the logs always have it.

---

### Question 8 | Kustomize Overlay: Images + Replicas + Labels

## Question 8: Kustomize Overlay: Images + Replicas + Labels

```bash
cat <<'EOF' > /opt/course/8/prod/kustomization.yaml
resources:
  - ../base
namespace: ember
commonLabels:
  tier: web
images:
- name: nginx
  newTag: "1.27"
replicas:
- name: ember-app
  count: 4
EOF

kubectl apply -k /opt/course/8/prod

# verify the merged result before applying, if you want certainty:
kubectl kustomize /opt/course/8/prod | less
```

`kubectl kustomize` renders the overlay locally without touching the cluster -
grep it for the image and replicas before you apply. Editing the BASE files
instead of the overlay is the classic mistake (and the image tag was exactly
what slipped in the last exam).

---

### Question 9 | Security Context: Every Field

## Question 9: Security Context: Every Field

```bash
cat <<'EOF' | kubectl apply -n ingot -f -
apiVersion: v1
kind: Pod
metadata:
  name: guard-pod
spec:
  securityContext:
    runAsUser: 10000
    runAsNonRoot: true
  containers:
  - name: main
    image: busybox:1.36
    command: ["sleep", "3600"]
    securityContext:
      allowPrivilegeEscalation: false
      seccompProfile:
        type: RuntimeDefault
      capabilities:
        drop: ["ALL"]
        add: ["NET_BIND_SERVICE"]
EOF
```

Two levels: runAsUser/runAsNonRoot are pod-level, the rest are
container-level. The two you dropped last time (allowPrivilegeEscalation,
seccompProfile) are container fields - when a task lists five security
requirements, write all five before applying.

---

### Question 10 | Headless Service + SRV Capture

## Question 10: Headless Service + SRV Capture

```bash
cat <<'EOF' | kubectl apply -n foundry -f -
apiVersion: v1
kind: Service
metadata:
  name: ledger-headless
spec:
  clusterIP: None
  selector:
    app: ledger-api
  ports:
  - name: http
    port: 80
EOF

# run the lookup from a pod, capturing the output ON THE JUMPHOST
kubectl run dns-test -n foundry --image=busybox:1.36 --restart=Never -- sleep 3600
kubectl wait --for=condition=ready pod/dns-test -n foundry --timeout=60s
kubectl exec dns-test -n foundry -- nslookup -type=SRV _http._tcp.ledger-headless.foundry.svc.cluster.local \
  > /opt/course/10/srv.txt
```

Three details: clusterIP must be literally None; the port needs a NAME (http)
for SRV records to exist; and the redirect happens on the kubectl side -
`kubectl exec ... -- nslookup ... > file` captures the pod's output on the
jumphost. `kubectl run ... -- nslookup > file` captures only kubectl's own
"pod created" message - the exact freeze from last exam.

---

### Question 11 | Kustomize: Namespace + commonLabels

## Question 11: Kustomize: Namespace + commonLabels

```bash
cat <<'EOF' > /opt/course/11/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: crucible
resources:
  - deployment.yaml
  - service.yaml
  - configmap.yaml
commonLabels:
  app: crucible-app
EOF

kubectl apply -k /opt/course/11

# the proof that the labels landed: the service now has endpoints
kubectl get endpoints crucible-svc -n crucible
```

Notice the trap in the input: the Service selects `app: crucible-app` but the
deployment only has `component: api`. Only commonLabels bridges that gap -
without it the service exists with zero endpoints, a classic exam gotcha.

---

### Question 12 | Readiness Probe Troubleshooting

## Question 12: Readiness Probe Troubleshooting

```bash
# diagnose: pods Running but not Ready
kubectl get pods -n tuyere
kubectl describe pod -n tuyere -l app=tuyere-web
# -> Readiness probe failed: HTTP probe to port 8080... connection refused
# nginx listens on 80, not 8080.

# fix the deployment
kubectl edit deployment tuyere-web -n tuyere
#   readinessProbe.httpGet.port: 8080  ->  80

# verify
kubectl rollout status deployment/tuyere-web -n tuyere --timeout=120s
kubectl get deployment tuyere-web -n tuyere
```

A pod stuck at 1/2 Running with unready status is almost always a probe:
`describe` prints the failing probe right in the Events section. Change the
deployment, not the pod - the rollout replaces the pods for you.

---

### Question 13 | Projected Volume: Token Audience + ConfigMap

## Question 13: Projected Volume: Token Audience + ConfigMap

```bash
kubectl create serviceaccount billet-sa -n billet

cat <<'EOF' | kubectl apply -n billet -f -
apiVersion: v1
kind: Pod
metadata:
  name: billet-pod
spec:
  serviceAccountName: billet-sa
  containers:
  - name: main
    image: busybox:1.36
    command: ["sleep", "3600"]
    volumeMounts:
    - name: tokens
      mountPath: /var/run/secrets/tokens
  volumes:
  - name: tokens
    projected:
      sources:
      - serviceAccountToken:
          audience: billet-aud
          expirationSeconds: 3600
          path: token
      - configMap:
          name: billet-cfg
          items:
          - key: cfg.txt
            path: cfg.txt
EOF
```

The `audience` field is the part that got dropped last time: it mints a token
valid only for services that expect that audience. Two sources under one
`projected.sources` list is the whole volume - no extra volumes needed.

---

### Question 14 | Helm Rollback Through History

## Question 14: Helm Rollback Through History

```bash
# see where the release stands
helm list -n wrought
helm history forge-web -n wrought

# step 1: upgrade to 3 replicas (becomes revision 3)
helm upgrade forge-web /tmp/forge-chart -n wrought --reuse-values --set replicaCount=3

# step 2: roll back to revision 2 through helm
helm rollback forge-web 2 -n wrought

# verify the trail
helm history forge-web -n wrought
kubectl get deployment forge-web -n wrought
```

`helm rollback` creates a NEW revision (revision 4 here) carrying revision 2's
config - history grows, it never shrinks. Scaling with `kubectl scale` gets
the replica count right but leaves no revisions and no rollback entry: the
history checks fail. Use the tool the task names.
