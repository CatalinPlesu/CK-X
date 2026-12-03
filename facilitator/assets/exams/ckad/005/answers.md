# CKAD Targeted Lab - 5 (Shipwright) - Answers

> Total: 100 points across 16 questions. Built from the DeepSeek v2 recalibration:
> helm lifecycle anchor drills (16 pts), kustomize generators and overlays (13),
> local registry pushes (12), network policies end-to-end (7), crashloop and
> security context fine print (12), ephemeral debugging and headless SRV (12),
> and a scaffolded CRD schema question (6).

## Question 1: Registry Push + Non-Root Deployment

```bash
cat <<'EOF' > /opt/course/1/Dockerfile
FROM golang:1.21 AS builder
WORKDIR /src
COPY main.go go.mod ./
RUN CGO_ENABLED=0 go build -o quay-app .

FROM alpine:3.19
RUN addgroup -S app && adduser -S app -G app -u 10001
USER app
WORKDIR /app
COPY --from=builder /src/quay-app .
CMD ["./quay-app"]
EOF

cd /opt/course/1
docker build -t localhost:5000/quay-app:v1 .
docker push localhost:5000/quay-app:v1

kubectl create deployment quay-app \
  --image=localhost:5000/quay-app:v1 \
  --replicas=1 \
  -n quay
kubectl -n quay rollout status deployment/quay-app --timeout=180s
```

The USER directive is the point of this drill: without it the container runs as uid 0 and the non-root check fails.

Push-then-deploy divergence is the targeted failure mode: pushing the image but never creating the deployment (or creating a deployment that points at a tag that was never pushed) fails half the checks.

Check the registry side yourself with `curl -s localhost:5000/v2/quay-app/tags/list`.

The cluster can pull the image because the minikube node mirrors localhost:5000 to host.minikube.internal:5000 - always tag the image exactly `localhost:5000/quay-app:v1`.


---

## Question 2: Kustomize Generators

```bash
cat <<'EOF' > /opt/course/2/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: rigging
configMapGenerator:
- name: app-config
  files:
  - app.properties
secretGenerator:
- name: app-creds
  files:
  - creds.txt
EOF

kubectl apply -k /opt/course/2

# see what got generated
kubectl get configmaps,secrets -n rigging
```

configMapGenerator/secretGenerator append a content hash to the name (app-config-7d8k4c2f6b), which is expected kustomize behavior - the grader accepts any hash.

Using `literals: password=rigpass` for the secretGenerator instead of `files: creds.txt` scores the same: the grader decodes the Secret and looks for password=rigpass.

Creating the objects with `kubectl create configmap`/`kubectl create secret` scores nothing on the generator check: this question grades the configMapGenerator and secretGenerator entries in kustomization.yaml.

`kubectl apply -k /opt/course/2` is what puts both generated objects into the rigging namespace (with `namespace: rigging` set in the kustomization).


---

## Question 3: Kustomize Overlay Image/Replica/Label

```bash
cat <<'EOF' > /opt/course/3/overlays/prod/kustomization.yaml
resources:
  - ../base
namespace: keel
commonLabels:
  tier: web
images:
- name: nginx
  newTag: "1.27"
replicas:
- name: keel-app
  count: 3
EOF

kubectl apply -k /opt/course/3/overlays/prod

# verify the merged result before applying, if you want certainty:
kubectl kustomize /opt/course/3/overlays/prod | grep -E 'image:|replicas:'
```

`kubectl kustomize` renders the overlay locally without touching the cluster - grep it for the image and replicas before you apply.

A patch replacing the image instead of the images transformer also passes: the grader reads the applied Deployment's image, not which transformer produced it.

The classic mistake is editing the BASE files instead of the overlay - the task says the overlay ONLY, and the base still has nginx:1.25 with 1 replica.

The `namespace: keel` line in the overlay is what places the Deployment into the keel namespace, since the base declares none.


---

## Question 4: Helm Create + Install

```bash
helm create /opt/course/4/my-app

# edit /opt/course/4/my-app/values.yaml and set:
#   replicaCount: 2
#   image:
#     repository: nginx
#     tag: "1.27-alpine"
#   service:
#     type: ClusterIP

helm install rudder-app /opt/course/4/my-app -n rudder

# verify
helm list -n rudder
kubectl get deployment,service -n rudder
```

The scaffold comes from `helm create`; the graded end state comes from values.yaml, so set all four values there before installing.

The generated chart names resources after the release, so release `rudder-app` produces deployment `rudder-app` and service `rudder-app` in the rudder namespace.

The default scaffold already uses repository nginx and ClusterIP, but set every requested value explicitly anyway - the image tag and replicaCount are the two that actually change the rendered output.

If the first install used wrong values, fix values.yaml and run `helm upgrade rudder-app /opt/course/4/my-app -n rudder` rather than deleting and reinstalling.


---

### Question 5 | Helm Upgrade, Broken Revision, Rollback

## Question 5: Helm Upgrade, Broken Revision, Rollback

```bash
# where the release stands right now (revision 2, nginx:1.26, 2 replicas)
helm list -n galleon
helm history galleon-app -n galleon

# step 1: deliberately break it - this becomes revision 3
helm upgrade galleon-app /opt/course/5/galleon-chart -n galleon \
  --set image=nginx:1.99-nonexistent

# step 2: watch the rollout stall on the unpullable image
kubectl get pods -n galleon -l app=galleon-app

# step 3: roll back to the last good revision
helm rollback galleon-app 2 -n galleon

# step 4: confirm the trail and the recovered state
helm history galleon-app -n galleon
kubectl rollout status deployment/galleon-app -n galleon --timeout=120s
kubectl get pods -n galleon -l app=galleon-app
```

The broken upgrade still lands as revision 3 even though its pods never run: helm records the release config, not pod health.
`helm rollback galleon-app 2` re-deploys revision 2's manifest as a NEW revision 4 carrying the description "Rollback to 2" - history grows, it never shrinks.
After the rollback the deployment image is nginx:1.26 again and the rollout replaces the broken pods, so 2 replicas end up Running and Ready.
Do not fix the image with another `helm upgrade` or with `kubectl set image`: that would leave no "Rollback to 2" entry and the history checks fail.


---

### Question 6 | Rescue a Rollback Aimed at a Broken Revision

## Question 6: Rescue a Rollback Aimed at a Broken Revision

```bash
# diagnose: which revision is broken, and where did it come from?
helm history regatta-app -n regatta
kubectl get pods -n regatta

# revision 3 introduced nginx:9.9-nonexistent, and revision 4 is a rollback ONTO
# that broken state - so revision 2 (nginx:1.27) is the last known good revision
helm rollback regatta-app 2 -n regatta

# confirm the rescue
helm history regatta-app -n regatta
kubectl rollout status deployment/regatta-app -n regatta --timeout=120s
kubectl get pods -n regatta
```

`helm history` is the diagnostic tool here: the DESCRIPTION column shows revision 4 as "Rollback to 3", which is exactly why the pods still cannot pull their image.
Rolling back to revision 2 appends a new revision 5 ("Rollback to 2") running nginx:1.27, and the rollout brings both replicas Ready.
Picking the highest revision (4) repeats the original mistake; the fix is the last revision whose description shows no rollback onto broken state.


---

### Question 7 | Default-Deny + Allow + End-to-End Proof

## Question 7: Default-Deny + Allow + End-to-End Proof

```bash
# baseline while the namespace is still open - both clients should reach api-svc
kubectl exec -n harbor deploy/net-client -- wget -q -O- -T 5 http://api-svc
kubectl exec -n harbor deploy/net-other -- wget -q -O- -T 5 http://api-svc

cat <<'EOF' | kubectl apply -f -
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-all
  namespace: harbor
spec:
  podSelector: {}
  policyTypes:
  - Ingress
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-api
  namespace: harbor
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

# prove the positive flow: net-client reaches api-svc
kubectl exec -n harbor deploy/net-client -- wget -q -O- -T 5 http://api-svc

# prove the negative flow: net-other is blocked (wget times out)
kubectl exec -n harbor deploy/net-other -- wget -q -O- -T 5 http://api-svc
```

`deny-all` selects every pod with an empty `podSelector: {}`, declares `policyTypes: ["Ingress"]` and has NO ingress rules, so nothing may enter the namespace.
`allow-api` is a separate policy whose `podSelector` targets `app=api`; its single ingress rule admits only pods labeled `app=client` on TCP 80.
The last `wget` from net-other hangs and exits non-zero - that failure IS the proof the policy works, not a mistake to debug.
NetworkPolicy propagation is asynchronous, so give the e2e commands a retry if they flake right after applying.


---

### Question 8 | CrashLoop Diagnosis + Fix With No Stale Restarts

## Question 8: CrashLoop Diagnosis + Fix With No Stale Restarts

```bash
# diagnose: the logs show exactly why the container dies
kubectl logs deployment/capsize-agent -n capsize

# fix: set the missing environment variable on the container
kubectl set env deployment/capsize-agent -n capsize MISSING_CONFIG=ready

# the rollout replaces the broken pod with a corrected one
kubectl rollout status deployment/capsize-agent -n capsize --timeout=120s
kubectl get pods -n capsize -l app=capsize-agent
```

The logs print `FATAL: MISSING_CONFIG is not set` and the container exits 1 immediately, which is why kubectl shows CrashLoopBackOff.
A pod's env block is immutable, so the fix must land on the Deployment (`kubectl set env` or an edited manifest), never by patching the pod in place.
The rollout terminates the old crashing pod and starts a fresh one with `MISSING_CONFIG=ready`, so the new pod runs and is Ready with restartCount 0.
If a stale pod with accumulated restarts ever lingers, delete it: `kubectl delete pod <pod> -n capsize` and let the Deployment recreate it.


---

### Question 9 | Full SecurityContext: Every Field

## Question 9: Full SecurityContext: Every Field

```bash
mkdir -p /opt/course/9

cat <<'EOF' > /opt/course/9/galley-pod.yaml
apiVersion: v1
kind: Pod
metadata:
  name: galley-pod
  namespace: galley
spec:
  securityContext:
    runAsUser: 10000
    runAsNonRoot: true
  containers:
  - name: main
    image: busybox:1.36
    command: ["sleep", "infinity"]
    securityContext:
      allowPrivilegeEscalation: false
      seccompProfile:
        type: RuntimeDefault
      capabilities:
        drop: ["ALL"]
        add: ["NET_BIND_SERVICE"]
      readOnlyRootFilesystem: true
    volumeMounts:
    - name: tmp
      mountPath: /tmp
  volumes:
  - name: tmp
    emptyDir: {}
EOF

kubectl apply -f /opt/course/9/galley-pod.yaml

# verify it comes up and really runs as uid 10000
kubectl get pod galley-pod -n galley -w
kubectl exec galley-pod -n galley -- id
```

Six fields across two levels: runAsUser/runAsNonRoot are pod-level, the other
four are container-level under securityContext.

The readonly root filesystem breaks writes outside /tmp, which is exactly why
the writable emptyDir mounted at /tmp belongs in the same manifest - most
programs (and busybox itself) want scratch space there.

Dropping ALL capabilities and re-adding only NET_BIND_SERVICE is the standard
"least privilege but still bindable on port 80" pattern the exam likes.

---



---

### Question 10 | Ephemeral Debug Container -> DNS Output File

## Question 10: Ephemeral Debug Container -> DNS Output File

```bash
# nginx has no shell, so attach a busybox debug container and get an
# interactive shell inside the pod's network namespace
kubectl debug -it dinghy-app -n dinghy --image=busybox:1.36 -- sh

# inside that shell run the lookup
nslookup kubernetes.default.svc.cluster.local

# copy the output into the answer file on the jumphost
cat > /opt/course/10/dns.txt <<'EOF'
Server:    10.96.0.10
Address 1: 10.96.0.10 kube-dns.kube-system.svc.cluster.local

Name:      kubernetes.default.svc.cluster.local
Address 1: 10.96.0.1 kubernetes.default.svc.cluster.local
EOF

# non-interactive alternative: run the lookup and pull it from the
# ephemeral container's logs
kubectl debug dinghy-app -n dinghy --image=busybox:1.36 -- nslookup kubernetes.default.svc.cluster.local
kubectl logs dinghy-app -n dinghy -c $(kubectl get pod dinghy-app -n dinghy -o jsonpath='{.spec.ephemeralContainers[0].name}') > /opt/course/10/dns.txt
```

The nginx image ships no shell, so `kubectl exec` is a dead end - `kubectl
debug` with an ephemeral container is the only way in.

busybox nslookup ignores resolv.conf search domains, so the bare name
`kubernetes.default.svc` returns NXDOMAIN - always query the full FQDN.

Whatever the interactive shell prints lives only in that terminal - the
answer file is on the JUMPHOST filesystem, so you must paste or redirect the
output into /opt/course/10/dns.txt yourself.

---



---

### Question 11 | Projected SA Token: Audience + Decoded JWT Proof

## Question 11: Projected SA Token: Audience + Decoded JWT Proof

```bash
# pod specs are immutable: volumes cannot be added in place
kubectl get pod compass-pod -n compass -o yaml > /opt/course/11/compass-pod.yaml

cat <<'EOF' | kubectl apply -n compass -f -
apiVersion: v1
kind: Pod
metadata:
  name: compass-pod
  namespace: compass
spec:
  serviceAccountName: compass-sa
  containers:
  - name: main
    image: busybox:1.36
    command: ["sleep", "infinity"]
    volumeMounts:
    - name: token-vol
      mountPath: /var/run/secrets/tokens
  volumes:
  - name: token-vol
    projected:
      sources:
      - serviceAccountToken:
          audience: compass-aud
          expirationSeconds: 3600
          path: token
EOF

kubectl wait --for=condition=ready pod/compass-pod -n compass --timeout=60s

# prove the audience: decode the JWT payload (middle segment, base64url)
kubectl exec compass-pod -n compass -- \
  sh -c "cut -d. -f2 /var/run/secrets/tokens/token | tr '\-_' '\+/' | base64 -d"
# -> {"aud":["compass-aud"],...}
```

The audience field is the point: it mints a token only services expecting
`compass-aud` will accept - a plain token mount is not enough.

Volumes are immutable on a running pod, so the flow is export, edit, delete,
re-apply - the recreated pod must come back Running.

The token file lands at mountPath + path, i.e. /var/run/secrets/tokens/token
with volume token-vol, mountPath /var/run/secrets/tokens and path token.

JWT payloads are base64url, not plain base64 - swap `-`/`_` for `+`/`/` and
add `=` padding before `base64 -d`, or the tail of the JSON silently truncates.

---



---

### Question 12 | Headless Service + SRV Record Capture

## Question 12: Headless Service + SRV Record Capture

```bash
cat <<'EOF' | kubectl apply -n lighthouse -f -
apiVersion: v1
kind: Service
metadata:
  name: beacon-headless
  namespace: lighthouse
spec:
  clusterIP: None
  selector:
    app: beacon-api
  ports:
  - name: http
    port: 80
EOF

# run the lookup from a throwaway busybox pod
kubectl run lookup -n lighthouse --image=busybox:1.36 --restart=Never -- sleep 60
kubectl wait --for=condition=ready pod/lookup -n lighthouse --timeout=60s

# the redirect happens on the kubectl side, so the file lands on the jumphost
kubectl exec lookup -n lighthouse -- \
  nslookup -type=SRV beacon-headless.lighthouse.svc.cluster.local > /opt/course/12/srv.txt

kubectl delete pod lookup -n lighthouse
```

clusterIP must be literally None - that is the whole definition of headless,
and it makes DNS answer with the pod IPs instead of one virtual IP.

The saved output shows one `service =` line per endpoint:
`beacon-headless.lighthouse.svc.cluster.local  service = 0 50 80
10-244-x-x.beacon-headless.lighthouse.svc.cluster.local`.

busybox nslookup does not print the literal string SRV anywhere - the
`service =` answer lines ARE the SRV records, so the grader accepts them as
evidence.

The redirect must sit on the kubectl command - `kubectl run ... -- nslookup
... > file` captures only kubectl's own "pod created" chatter.

---



---

# CKAD Targeted Lab - 5 - Question 13 Answers

## Question 13: LimitRange Defaults + ResourceQuota

```bash
cat <<'EOF' | kubectl apply -n dockyard -f -
apiVersion: v1
kind: LimitRange
metadata:
  name: dockyard-limits
  namespace: dockyard
spec:
  limits:
  - type: Container
    defaultRequest:
      cpu: 200m
      memory: 256Mi
    default:
      cpu: 500m
      memory: 512Mi
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: dockyard-quota
  namespace: dockyard
spec:
  hard:
    pods: "4"
    requests.cpu: "1"
EOF

# inspect what the API server stored
kubectl describe limitrange dockyard-limits -n dockyard
kubectl get resourcequota dockyard-quota -n dockyard -o yaml
```

The two field names trip people up: `default` holds the LIMITS and
`defaultRequest` holds the REQUESTS - swapping them inverts the whole task.

`type: Container` is mandatory on the limits entry; without it the API
server rejects the LimitRange outright.

Quota keys with dots must be quoted in YAML (`requests.cpu: "1"`), and the
values are strings - `4` unquoted usually still lands, but `"4"` is the
canonical form the graders compare against.

This task is graded spec-only: nothing is deployed, so creating test pods
only wastes exam minutes and can push the quota over its own hard limit.

---



---

# CKAD Targeted Lab - 5 - Question 14 Answers

## Question 14: Ingress Path Routing

```bash
cat <<'EOF' | kubectl apply -n berth -f -
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: berth-ing
  namespace: berth
spec:
  rules:
  - host: berth.example.com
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

# verify the object landed
kubectl get ingress berth-ing -n berth -o yaml
```

Both paths belong under ONE rule for the shared host - two separate rules
with the same host also grade correctly here, but one rule with two
`http.paths` entries is the canonical answer.

The v1 backend shape is the trap: it is
`backend.service.name` + `backend.service.port.number`, not the old
`serviceName`/`servicePort` fields that the API server now rejects.

`pathType: Prefix` is required in v1; `Exact` would also grade for these
literal paths but Prefix is what the task intends.

No ingress controller is installed for this lab - routing is verified on
the object spec, so do not wait for an address or curl anything.

---



---

# CKAD Targeted Lab - 5 - Question 15 Answers

## Question 15: Sidecar + Adapter Pattern

```bash
cat <<'EOF' | kubectl apply -n skiff -f -
apiVersion: v1
kind: Pod
metadata:
  name: skiff-processor
  namespace: skiff
spec:
  containers:
  - name: main
    image: busybox:1.36
    command: ["sh", "-c", "while true; do date >> /var/log/skiff/log.txt; sleep 2; done"]
    volumeMounts:
    - name: log-vol
      mountPath: /var/log/skiff
  - name: adapter
    image: busybox:1.36
    command: ["sh", "-c", "tail -f /var/log/skiff/log.txt"]
    volumeMounts:
    - name: log-vol
      mountPath: /var/log/skiff
  volumes:
  - name: log-vol
    emptyDir: {}
EOF

# confirm both containers are up
kubectl get pod skiff-processor -n skiff
```

The volume is declared ONCE under `spec.volumes` and mounted by BOTH
containers - declaring two separate volumes is the classic mistake and
breaks the whole sharing idea.

Mount both containers at the SAME path `/var/log/skiff` so the adapter
reads exactly the file the main container writes.

The writer must append into the MOUNT path (`/var/log/skiff/log.txt`) -
a loop writing to some other directory earns zero for the writer check.

`emptyDir: {}` is enough; a `tail -f` on the adapter keeps it running and
demonstrates the read side of the pattern.

---



---

# CKAD Targeted Lab - 5 - Question 16 Answers

## Question 16: CRD Schema Validation

```bash
# edit /opt/course/16/crd.yaml - inside the v1 version's schema, the spec
# property gains required + enum (everything else stays as scaffolded)
cat <<'EOF' > /opt/course/16/crd.yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: widgets.q16.example.com
spec:
  group: q16.example.com
  names:
    plural: widgets
    singular: widget
    kind: Widget
    shortNames:
    - wg
  scope: Namespaced
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            required:
            - size
            - color
            properties:
              size:
                type: integer
              color:
                type: string
                enum:
                - red
                - blue
                - green
EOF

kubectl apply -f /opt/course/16/crd.yaml

# create the valid instance
kubectl apply -f /opt/course/16/valid-widget.yaml -n q16
kubectl get widget my-widget -n q16 -o yaml

# prove the schema bites: both of these must FAIL
kubectl apply -f /opt/course/16/invalid-missing.yaml -n q16   # missing required color
kubectl apply -f /opt/course/16/invalid-enum.yaml -n q16     # purple is outside the enum
```

`required` lives on the spec PROPERTY object alongside `properties` - the
common error is nesting it inside one of the property definitions instead.

The enum is a sibling of `type: string` on the color property; `purple`
then fails validation with an "Unsupported value" error.

CRDs are cluster-scoped: `kubectl apply -f crd.yaml` and
`kubectl get crd widgets.q16.example.com` take NO `-n` flag - only the
Widget instance goes into the `q16` namespace.

`kubectl explain widget.spec` reads the schema the API server currently
has, so it flips to show required and enum only AFTER the edited CRD is
applied - a good mid-task checkpoint.

---



---

