# CKAD Targeted Lab - 6 (Recalibration) - Answers

> Total: 100 points across 15 questions. Built from the Qwen recalibration:
> registry build-push-deploy (7), security-context crashloop fix (7),
> kustomize generators and overlay patches (13), bitnami helm install with
> overrides (6), helm rollback to the last stable revision (7), failed-release
> rescue (7), network policies proven end-to-end (7), StatefulSet with
> headless SRV (7), ephemeral debugging on a shell-less pod (6), init
> container DNS dependency (7), projected audience token (7), quota and
> limit range with a conforming pod (7), CRD instance on a pre-installed
> definition (5), and the adapter pattern (7).

### Question 1 | Fix Broken Dockerfile, Build, Push, Deploy Non-Root

## Question 1: Fix Broken Dockerfile, Build, Push, Deploy Non-Root

```bash
# fix the Dockerfile: add a non-root USER
cat <<'EOF' > /opt/course/1/Dockerfile
FROM busybox:1.36
WORKDIR /www
COPY index.html .
USER 1000
CMD ["httpd", "-f", "-p", "80", "-h", "/www"]
EOF

# build and push to the local registry
docker build -t localhost:5000/myapp:v1 /opt/course/1
docker push localhost:5000/myapp:v1

# deploy
kubectl create deployment app-deploy \
  --image=localhost:5000/myapp:v1 \
  --replicas=2 \
  -n registry
kubectl -n registry rollout status deployment/app-deploy --timeout=180s
```

The only bug in the Dockerfile is the missing USER directive, so adding
`USER 1000` before the CMD is a complete fix and any uid works.

Port 80 is not a problem for a non-root process inside a pod because the
kubelet sets the unprivileged-port start to 0 in every pod network namespace,
so the corrected image goes Ready without changing the port.

The registry runs on the jumphost at localhost:5000 and the minikube node
pulls `localhost:5000/...` images through its containerd mirror, which the
setup configures for you.

---



---

### Question 2 | Harden Crash Looping Pod with securityContext

## Question 2: Harden Crash Looping Pod with securityContext

```bash
# diagnose: the entrypoint exits when it runs as uid 0
kubectl get pod secure-worker -n secfix
kubectl logs secure-worker -n secfix --previous

# fix: export, add the securityContext, replace the pod
kubectl get pod secure-worker -n secfix -o yaml > /opt/course/2/pod.yaml
vim /opt/course/2/pod.yaml        # pod-level: runAsNonRoot/runAsUser/seccompProfile
                                 # container-level: allowPrivilegeEscalation: false
kubectl delete pod secure-worker -n secfix
kubectl apply -f /opt/course/2/pod.yaml
```

The pod section you need looks like this:

```yaml
spec:
  securityContext:          # pod level
    runAsNonRoot: true
    runAsUser: 1000
    seccompProfile:
      type: RuntimeDefault
  containers:
  - name: worker
    image: busybox:1.36
    command: ["sh","-c","[ \"$(id -u)\" -ne 0 ] && echo locked-in && sleep infinity"]
    securityContext:        # container level
      allowPrivilegeEscalation: false
```

The command only sleeps when `id -u` is not 0, so `runAsUser: 1000` is what
stops the crash loop and `runAsNonRoot: true` documents the intent.

Pod spec securityContext fields are immutable, so patching a live pod is
rejected - deleting and recreating the pod is the required move, which the
question states up front.

---



---

### Question 3 | Kustomize configMapGenerator + secretGenerator

## Question 3: Kustomize configMapGenerator + secretGenerator

```bash
cat <<'EOF' > /opt/course/3/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
configMapGenerator:
- name: app-config
  literals:
  - APP_ENV=production
  files:
  - config.properties
secretGenerator:
- name: db-secret
  literals:
  - DB_PASS=supersecret
EOF

# render check (no apply needed)
kubectl kustomize /opt/course/3
```

A generator entry can mix `literals` and `files` in the same configMapGenerator,
which is exactly what this task asks for.

The names come out with a hash suffix like `app-config-7d8k4c2f6b` and
`db-secret-m2fm95tb26`, and that is correct kustomize behavior, not a mistake.

There is nothing to apply here - the grader renders your kustomization with
`kubectl kustomize`, so a syntax error or a missing generator costs the
render points.

---



---

### Question 4 | Kustomize Image + Replicas Patch, Then Apply

## Question 4: Kustomize Image + Replicas Patch, Then Apply

```bash
# images transformer route
cat <<'EOF' > /opt/course/4/kustomization.yaml
resources:
- deployment.yaml
images:
- name: localhost:5000/myapp
  newTag: v2
patches:
- target:
    kind: Deployment
    name: myapp
  patch: |-
    - op: replace
      path: /spec/replicas
      value: 3
namespace: kustover
EOF

# render first, then apply
kubectl kustomize /opt/course/4 | grep -E 'image:|replicas:'
kubectl apply -k /opt/course/4
kubectl -n kustover get deployment myapp
```

The images transformer only needs the repository part, and `newTag: v2`
renders `localhost:5000/myapp:v2` - a `newTag` on the full image string would
be wrong, because kustomize then rewrites the tag of an image it never matched.

A strategic-merge patch on `spec.replicas` or the JSON6902 patch shown here
are both accepted - the grader only checks the rendered result and the cluster
state.

The base kustomization sets no namespace, so either `namespace: kustover` in
the kustomization or `kubectl apply -k ... -n kustover` is required for the
Deployment to land in the right namespace.

The v2 image does not exist in the registry, so the pods stay in
ImagePullBackOff - that is expected and the grader deliberately never checks
pod readiness for this question.

---



---

### Question 5 | Helm Install bitnami/nginx with --set Overrides

## Question 5: Helm Install bitnami/nginx with --set Overrides

```bash
# the bitnami repo is already configured by the setup
helm repo list

helm install web-nginx bitnami/nginx -n helm-ns \
  --set service.type=NodePort \
  --set replicaCount=2

kubectl -n helm-ns get svc,pods -w
```

`--set service.type=NodePort` rewrites the chart's Service, so the deployed
Service (named `web-nginx` for this release) shows `TYPE: NodePort` in
`kubectl get svc`.

`--set replicaCount=2` scales the workload away from the chart default of 1,
and the grader checks readyReplicas, so the pull of the bitnami image has to
succeed - if pods stay Pending, check `kubectl describe pod` for image errors.

Both overrides must come from your helm command, because the grader inspects
the resulting release and resources, not your shell history.

---



---

### Question 6 | Helm Rollback to the Last Stable Revision

## Question 6: Helm Rollback to the Last Stable Revision

```bash
# diagnose: which revision was live before the broken upgrade?
helm history web-nginx -n helm-roll
# 1  ... superseded   web-chart-0.1.0  (nginx:1.25)
# 2  ... superseded   web-chart-0.1.0  (nginx:1.26)   <- last stable
# 3  ... deployed     web-chart-0.1.0  (nginx:99.99-nonexistent)  <- broken

# rescue: roll back to revision 2
helm rollback web-nginx 2 -n helm-roll

kubectl -n helm-roll get pods -o wide
helm history web-nginx -n helm-roll
```

The history status alone does not tell you which revision was healthy, so the
decisive fact is that the broken upgrade (revision 3) is the newest entry and
the image tag `99.99-nonexistent` cannot exist - the revision right before it
is the rollback target.

`helm rollback web-nginx 2` appends revision 4 with the description
`Rollback to 2`, and the grader greps the plain `helm history` text for
exactly that trail - `kubectl rollout undo` cannot produce it.

After the rollback the deployment returns to nginx:1.26 with 2 ready replicas.

---



---

### Question 7 | Rescue a Failed Release After a Failed Rollback

## Question 7: Rescue a Failed Release After a Failed Rollback

```bash
# diagnose
helm history broken-app -n helm-rescue
# 1  ... superseded  (nginx:1.25)     <- good
# 2  ... failed      (nginx:404-broken)
# 3  ... failed      Rollback to 2    <- rollback onto the SAME broken tag

helm get values broken-app -n helm-rescue

# rescue route A: roll back to the revision that predates the breakage
helm rollback broken-app 1 -n helm-rescue

# rescue route B: corrective upgrade with a working tag
helm upgrade broken-app /opt/course/7/broken-chart -n helm-rescue --set image.tag=1.26

kubectl -n helm-rescue get pods
helm history broken-app -n helm-rescue
```

The trap is the `Rollback to 2` entry: someone rolled back onto the very
revision that contained the broken image, so the newest entry is failed and
the pods are still in ImagePullBackOff.

`helm get values` confirms the currently stored image tag is `404-broken`,
which tells you the rollback target must be revision 1 - or that you should
upgrade with a good tag instead.

Either rescue route appends a fourth revision that ends up deployed, and the
grader accepts both because it only checks the newest revision status, the
revision count, the running nginx tag, and the 2 ready replicas.

---



---

### Question 8 | NetworkPolicy Default Deny + Selective Allow

## Question 8: NetworkPolicy Default Deny + Selective Allow

```bash
cat <<'EOF' | kubectl apply -n netpol-ns -f -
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
  name: allow-frontend
spec:
  podSelector:
    matchLabels:
      app: backend
  policyTypes:
  - Ingress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          role: frontend
    ports:
    - protocol: TCP
      port: 8080
EOF

# prove it end to end
kubectl exec -n netpol-ns $(kubectl get pods -n netpol-ns -l role=frontend -o name | head -1) -- \
  wget -q -T 5 -O- http://backend-svc:8080
kubectl exec -n netpol-ns $(kubectl get pods -n netpol-ns -l role=nobody -o name | head -1) -- \
  wget -q -T 5 -O- http://backend-svc:8080
```

The default-deny is a separate policy with an empty `podSelector: {}` and no
`ingress:` section - stuffing both behaviors into one policy is the classic
mistake and does not block anything.

The allow policy selects the DESTINATION pods (`app: backend`), not the
clients, and the `from` block names the allowed clients (`role: frontend`).

The port matters: the backend listens on 8080 behind `backend-svc`, so the
policy must say TCP 8080 or the traffic is still dropped.

With the CNI enforcing policies, the frontend wget returns the backend page
while the intruder wget times out, which is exactly what the grader executes
in both directions.

---



---

### Question 9 | StatefulSet + Headless Service -> SRV Output File

## Question 9: StatefulSet + Headless Service -> SRV Output File

```bash
cat <<'EOF' | kubectl apply -f -
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: db-ss
  namespace: headless
spec:
  serviceName: db-svc
  replicas: 2
  selector:
    matchLabels:
      app: db
  template:
    metadata:
      labels:
        app: db
    spec:
      containers:
      - name: db
        image: busybox:1.36
        command: ["sleep", "infinity"]
---
apiVersion: v1
kind: Service
metadata:
  name: db-svc
  namespace: headless
spec:
  clusterIP: None
  selector:
    app: db
  ports:
  - name: http
    port: 80
EOF

kubectl -n headless rollout status statefulset/db-ss --timeout=180s

# capture the SRV resolution from inside db-ss-0
kubectl exec db-ss-0 -n headless -- \
  nslookup -type=SRV db-svc.headless.svc.cluster.local > /opt/course/9/srv.txt

cat /opt/course/9/srv.txt
```

A headless service (clusterIP: None) hands out no virtual IP - DNS answers with the individual pod IPs instead.

The StatefulSet is what makes the answer interesting: its pods are named db-ss-0 and db-ss-1, and with serviceName set each gets the stable DNS name db-ss-N.db-svc.headless.svc.cluster.local.

The SRV record for the service lists those pod names as targets, so the saved output shows "service =" lines containing db-ss-0 and db-ss-1 - busybox nslookup prints SRV answers in exactly that loose format.

The port must be NAMED (http) for the SRV record to exist: unnamed ports only produce A records, and the grader accepts any output that references the db-ss pods rather than strict SRV syntax.

---



---

### Question 10 | Ephemeral Debug Container on a Shell-less Pod

## Question 10: Ephemeral Debug Container on a Shell-less Pod

```bash
# registry.k8s.io/pause has no shell, so exec is a dead end - debug it instead.
# Non-interactive: run the connectivity test as the ephemeral container's command.
kubectl debug shellless-app -n ephemeral --image=busybox:1.36 -- \
  nslookup kubernetes.default.svc.cluster.local

# the output lives in the ephemeral container's logs - copy it to the jumphost
kubectl logs shellless-app -n ephemeral \
  -c $(kubectl get pod shellless-app -n ephemeral \
       -o jsonpath='{.spec.ephemeralContainers[0].name}') \
  > /opt/course/10/debug-output.txt

# interactive alternative
kubectl debug -it shellless-app -n ephemeral --image=busybox:1.36 -- sh
# ...then paste the nslookup/ping output into /opt/course/10/debug-output.txt
```

The pause image starts no processes you can exec into - `kubectl debug` with an ephemeral container is the only way to inspect that pod.

The ephemeral container joins the pod's network namespace, so its nslookup/ping sees exactly what shellless-app sees, including the cluster DNS.

busybox nslookup ignores resolv.conf search domains, so the bare name `kubernetes.default` returns NXDOMAIN - always query the full FQDN `kubernetes.default.svc.cluster.local`.

A non-interactive `kubectl debug ... -- nslookup ...` exits immediately after running, which is fine: .spec.ephemeralContainers persists in the pod spec even though the container is no longer running, and its logs stay readable.

The answer file is on the JUMPHOST filesystem - the redirect must be on the kubectl logs line, not on the kubectl debug line, or you capture kubectl's own messages instead of the test output.

The grader requires positive evidence of success: ping reply lines ("64 bytes ...") or a Name/Address resolution - a file showing only NXDOMAIN fails.

---



---

### Question 11 | Init Container DNS Wait Loop + Job

## Question 11: Init Container DNS Wait Loop + Job

```bash
cat <<'EOF' | kubectl apply -f -
apiVersion: batch/v1
kind: Job
metadata:
  name: data-processor
  namespace: initjob
spec:
  template:
    spec:
      restartPolicy: Never
      initContainers:
      - name: init-wait
        image: busybox:1.36
        command: ["sh", "-c", "until nslookup db-service.initjob.svc.cluster.local; do sleep 2; done"]
      containers:
      - name: main
        image: busybox:1.36
        command: ["sh", "-c", "echo data-processed"]
EOF

kubectl -n initjob wait --for=condition=complete job/data-processor --timeout=120s
kubectl -n initjob logs job/data-processor -c main
```

Init containers run to completion in order before the main container starts - that ordering is the whole point of the DNS gate here.

The until loop retries nslookup every 2 seconds; the moment db-service.initjob.svc.cluster.local resolves, the loop exits and the main container is allowed to run.

A ClusterIP service gets its DNS record regardless of whether it has endpoints, so db-service resolves right away and the Job completes - the graded behavior is the wait loop structure (nslookup + db-service in init-wait's command) plus the final succeeded: 1.

Jobs require restartPolicy Never or OnFailure on the pod template; omitting it defaults to Never.

Check progress with kubectl get job data-processor -n initjob, or read the init attempt with kubectl logs data-processor-xxxxx -c init-wait.

---



---

### Question 12 | Projected ServiceAccount Token with Audience

## Question 12: Projected ServiceAccount Token with Audience

```bash
cat <<'EOF' | kubectl apply -f -
apiVersion: v1
kind: Pod
metadata:
  name: api-client
  namespace: projtoken
spec:
  containers:
  - name: main
    image: busybox:1.36
    command: ["sleep", "infinity"]
    volumeMounts:
    - name: api-token
      mountPath: /var/run/secrets/tokens
  volumes:
  - name: api-token
    projected:
      sources:
      - serviceAccountToken:
          audience: my-api-audience
          expirationSeconds: 3600
          path: api-token
EOF

kubectl -n projtoken wait --for=condition=ready pod/api-client --timeout=120s

# prove the audience really is baked into the token
kubectl exec api-client -n projtoken -- \
  cut -d. -f2 /var/run/secrets/tokens/api-token | base64 -d 2>/dev/null; echo
```

A projected volume with a serviceAccountToken source is how you request a purpose-bound token: audience, expirationSeconds, and path all live under sources[].serviceAccountToken.

The audience is the point of the drill - a plain automounted token carries no custom audience, and the grader decodes the JWT payload and greps for "my-api-audience".

The mounted file path is mountPath + path: with mountPath /var/run/secrets/tokens and path api-token the token lands at /var/run/secrets/tokens/api-token.

expirationSeconds 3600 bounds the token's lifetime; the API server issues a fresh token as the old one approaches expiry.

Base64url padding quirks can trip decoders - decoding inside the busybox container (cut -d. -f2 | base64 -d) is the quick sanity check.

---



---

### Question 13 | LimitRange + ResourceQuota + Conforming Pod

## Question 13: LimitRange + ResourceQuota + Conforming Pod

```bash
cat <<'EOF' | kubectl apply -f -
apiVersion: v1
kind: LimitRange
metadata:
  name: quota-limits
  namespace: quota-ns
spec:
  limits:
  - type: Container
    defaultRequest:
      cpu: 100m
    default:
      cpu: 500m
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: quota-pods
  namespace: quota-ns
spec:
  hard:
    pods: "5"
---
apiVersion: v1
kind: Pod
metadata:
  name: policy-check
  namespace: quota-ns
spec:
  containers:
  - name: web
    image: nginx:1.25
EOF

kubectl -n quota-ns get limitrange quota-limits resourcequota quota-pods
kubectl get pod policy-check -n quota-ns -o jsonpath='{.spec.containers[0].resources}'; echo
```

defaultRequest is what gets injected when the container specifies no request, default is the injected limit - both live under spec.limits[] with type: Container.

The admission plugin mutates the pod spec at creation: policy-check starts Running with cpu request 100m and limit 500m it never declared itself.

The ResourceQuota is a separate object - spec.hard.pods caps the namespace at 5 pods and is independent of the per-container defaults.

Quantity canonicalization works in your favor: submitting 0.1 instead of 100m still stores 100m, so the grader's exact string compare passes either way.

Watch the order only if you care about deterministic grading - create the LimitRange before the pod so the injection actually happens.

---



---

### Question 14 | Use a Pre-installed CRD (kind Backup)

## Question 14: Use a Pre-installed CRD (kind Backup)

```bash
cat <<'EOF' | kubectl apply -f -
apiVersion: stable.example.com/v1
kind: Backup
metadata:
  name: daily-backup
  namespace: backup-ns
spec:
  schedule: "0 2 * * *"
  retention: 7
EOF

kubectl get bak -n backup-ns
kubectl get backup daily-backup -n backup-ns -o jsonpath='{.spec}'; echo
```

The CRD is already installed - the task is purely creating a custom resource instance, not defining the CRD.

A custom resource manifest is a normal manifest: apiVersion stable.example.com/v1 (group/version of the CRD), kind Backup, metadata.name, and the spec fields the CRD schema requires (schedule and retention are required).

The short name bak comes from the CRD's names.shortNames - kubectl get bak -n backup-ns is the same API call as kubectl get backups.

Put the cron expression in quotes: "0 2 * * *" - bare asterisks would glob against your shell.

The grader reads only .spec - there is no controller in this cluster, so .status stays empty and is never checked.

---



---

### Question 15 | Multi-container Adapter Pattern Pod

## Question 15: Multi-container Adapter Pattern Pod

```bash
cat <<'EOF' | kubectl apply -f -
apiVersion: v1
kind: Pod
metadata:
  name: log-adapter
  namespace: logadapter
spec:
  containers:
  - name: app
    image: busybox:1.36
    command: ["sh", "-c", "while true; do date >> /logs/app.log; sleep 2; done"]
    volumeMounts:
    - name: log-vol
      mountPath: /logs
  - name: adapter
    image: busybox:1.36
    command: ["tail", "-f", "/logs/app.log"]
    volumeMounts:
    - name: log-vol
      mountPath: /logs
  volumes:
  - name: log-vol
    emptyDir: {}
EOF

kubectl -n logadapter wait --for=condition=ready pod/log-adapter --timeout=120s
kubectl exec log-adapter -n logadapter -c adapter -- tail -3 /logs/app.log
kubectl logs log-adapter -n logadapter -c adapter
```

emptyDir: {} creates a scratch volume shared by every container that mounts it in the same pod - it lives for the pod's lifetime, not any container's.

The adapter pattern shape: the app writes into the shared volume, the adapter re-formats or streams that same data (tail -f) without the app knowing.

Both containers mount log-vol at the SAME path /logs, so app's /logs/app.log IS adapter's /logs/app.log - this symmetry is what the grader checks on both containers.

The adapter's tail -f output is its container logs, so kubectl logs -c adapter streams the transformed log directly.

The write is verified functionally: the grader cats /logs/app.log from inside the pod and requires non-empty content, which proves the shared-volume plumbing rather than just the manifest.

---



---

