# CKAD Targeted Lab - 7 (Dry Dock) - Answers

> Total: 100 points across 17 questions. Built from the Claude v2 recalibration:
> Helm through a local chart repository (23), Kustomize with both patch types
> and a broken-kustomization repair (25), CRDs from schema authoring through a
> live operator controller (16), registry build-push-deploy chains (14),
> NetworkPolicy proven in both directions (6), a dual-fault crashloop that
> must be fixed without weakening security (6), headless SRV capture from an
> ephemeral container (5), and RBAC with a projected vault-audience token (5).

# Question 1: Install a Chart from the Local Repository (5 points)

```bash
# 1. add the local repository and see what it offers
helm repo add exam http://localhost:8879
helm search repo exam/webchart
# -> webchart 0.1.0 and webchart 0.2.0

# 2. the values file
cat <<'EOF' > /opt/course/1/blog-values.yaml
replicaCount: 2
service:
  port: 8080
EOF

# 3. install with the values file plus command-line overrides
helm install blog exam/webchart \
  --version 0.1.0 \
  -n q01 \
  -f /opt/course/1/blog-values.yaml \
  --set image.tag=1.26 \
  --set-string message=007

# watch it land
kubectl -n q01 rollout status deployment/blog-webchart --timeout=180s
kubectl get configmap blog-webchart-msg -n q01 -o jsonpath='{.data.message}'
# -> 007
```

Why `--set-string`: on Helm versions that coerce numeric-looking `--set` flags (older 3.x builds), a plain `--set message=007` stores the integer 7 and the ConfigMap renders `message: "7"`.

`--set-string message=007` guarantees the value stays a string on every Helm version, so `.data.message` is exactly `007`.

The values file carries `replicaCount: 2` and `service.port: 8080`, so the Deployment scales to 2 replicas and the Service listens on 8080.

The `--set image.tag=1.26` override wins over the chart default of 1.25, so the pods run `nginx:1.26`.


---

# Question 2: Roll Back to the Last Healthy Revision (7 points)

```bash
# what does the history look like?
helm history shop -n q02

# inspect the values of every revision
helm get values shop -n q02 --revision 1   # image.tag 1.25 - healthy, but older
helm get values shop -n q02 --revision 2   # image.tag 1.26 - healthy, NEWEST good one
helm get values shop -n q02 --revision 3   # image.tag 1.26-nope - never pullable
helm get values shop -n q02 --revision 4   # the already-made bad rollback onto revision 3

# the answer is revision 2
echo 2 > /opt/course/2/out/q02-revision.txt

# roll back through helm
helm rollback shop 2 -n q02
kubectl -n q02 rollout status deployment/shop-shop --timeout=180s

# confirm the trail
helm history shop -n q02
```

The trap: revision 4 is the newest entry, but it is the BROKEN rollback onto revision 3 that the setup already performed.

The newest healthy revision is 2, so `helm rollback shop 2` appends revision 5 with the description "Rollback to 2".

A rollback creates a NEW revision and the history keeps revisions 1..4 intact.

Reinstalling the release would wipe that history and fail the history checks - always repair through `helm rollback`.


---

# Question 3: Upgrade a Chart While Keeping Overrides (6 points)

```bash
helm upgrade api exam/webchart \
  --version 0.2.0 \
  -n q03 \
  --reuse-values \
  --set podAnnotations.team=platform \
  --set resources.limits.cpu=200m

kubectl -n q03 rollout status deployment/api-webchart --timeout=180s

# confirm nothing was lost and nothing slipped in
helm get values api -n q03
```

`--reuse-values` takes the old release's user-supplied values (replicaCount 2, image.tag 1.25, env FEATURE_X on) as the base and merges the new `--set` flags on top.

Because `image.tag: 1.25` is carried over, the 0.2.0 chart default of 1.26 never applies.

A bare `helm upgrade` without reuse would silently switch the image to `nginx:1.26` - that is the trap this question watches for.

`--reset-then-reuse-values`, or re-passing all previous values explicitly with `-f`/`--set`, reach the same end state; only the outcome is graded.

The effective cluster state must show 2 ready pods on `nginx:1.25`, pod annotation `team=platform`, container cpu limit `200m`, and env `FEATURE_X=on`.


---

# Question 4: Create, Lint, Package and Install Your Own Chart (5 points)

```bash
cd /opt/course/4
helm create notes

# Chart.yaml: bump version, set appVersion
cat <<'EOF' > notes/Chart.yaml
apiVersion: v2
name: notes
version: 0.3.0
appVersion: "2.0"
EOF

# values.yaml: EDIT the scaffolded file, do not replace it
# (the generated deployment/service/tests templates read the other keys)
sed -i 's/^replicaCount: 1/replicaCount: 2/' notes/values.yaml
sed -i 's/^  tag: ""/  tag: "1.25"/' notes/values.yaml
printf 'greeting: hello\n' >> notes/values.yaml

# the new template
cat <<'EOF' > notes/templates/notes-config.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ .Release.Name }}-notes
data:
  greeting: {{ .Values.greeting | quote }}
EOF

helm lint notes
helm package notes -d /opt/course/4/out

# install the packaged archive
helm install notes /opt/course/4/out/notes-0.3.0.tgz -n q04 --set greeting=howdy

kubectl -n q04 get configmap notes-notes -o jsonpath='{.data.greeting}'
# -> howdy
kubectl -n q04 rollout status deployment/notes --timeout=180s
```

Do NOT overwrite the scaffolded values.yaml with just your three keys.

The generated deployment, service and test-connection templates read `service.port`, `serviceAccount.create` and friends; blanking those makes every template render fail with nil pointer errors and both `helm lint` and `helm install` fail.

The template must READ `.Values.greeting` - hard-coding `hello` would ignore `--set greeting=howdy` and fail both the template rendering check and the ConfigMap check.

`| quote` renders `greeting: "howdy"` and keeps values like `007` safe as strings.

The image tag stays pinned to 1.25 because the scaffolded default falls back to appVersion `2.0` as the tag, and `nginx:2.0` pulls nothing - the pods would sit in ImagePullBackOff.


---

# Question 5 Answers - Generators + Rewritten References

## Question 5: Kustomize Generators + Rewritten References

```bash
cat <<'EOF' > /opt/course/5/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: q05
resources:
- deployment.yaml
configMapGenerator:
- name: web-config
  literals:
  - MODE=prod
  - REGION=eu
  files:
  - settings.conf
secretGenerator:
- name: web-secret
  literals:
  - token=abc123
EOF

# see the rewrite BEFORE touching the cluster
kubectl kustomize /opt/course/5 | grep -B2 -A1 'web-config-\|web-secret-'

kubectl apply -k /opt/course/5

# prove the rewrite on the live pod
kubectl exec deploy/web -n q05 -c web -- printenv MODE    # -> prod
kubectl exec deploy/web -n q05 -c web -- cat /etc/web/token  # -> abc123
```

The whole exercise is the automatic name-reference rewrite.
`deployment.yaml` references the unsuffixed names `web-config` and
`web-secret`, and kustomize rewrites both call sites - the `envFrom`
configMapRef and the `secretName` in the volume - to the generated names
`web-config-<hash>` / `web-secret-<hash>`.

Three ways to fail the grader here: creating the ConfigMap/Secret by hand with
`kubectl create` (the deployment keeps referencing the unsuffixed names, so
envFrom lands on nothing), editing `deployment.yaml` to point at a guessed
hash (the hash is a content checksum, it breaks on the next generator change),
or setting `disableNameSuffixHash: true` (the suffix is the point of the
exercise).

The `files:` entry generates a ConfigMap KEY named after the file, so the
cluster object carries `MODE`, `REGION` and `settings.conf` with the content
`retries=3`.


---

# Question 6 Answers - Overlay with BOTH Patch Types

## Question 6: Overlay with Strategic-Merge AND JSON6902 Patches

```bash
cat <<'EOF' > /opt/course/6/overlays/prod/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: q06
namePrefix: prod-
resources:
- ../../base
commonLabels:
  env: prod
images:
- name: nginx
  newTag: "1.26"
replicas:
- name: web
  count: 3
patches:
- target:
    kind: Deployment
    name: web
  patch: |-
    apiVersion: apps/v1
    kind: Deployment
    metadata:
      name: web
    spec:
      template:
        spec:
          containers:
          - name: web
            resources:
              limits:
                cpu: 200m
                memory: 128Mi
- target:
    kind: Service
    name: web
  patch: |-
    - op: replace
      path: /spec/ports/0/port
      value: 8080
EOF

# preview the merged result before applying
kubectl kustomize /opt/course/6/overlays/prod | less

kubectl apply -k /opt/course/6/overlays/prod
kubectl rollout status deployment/prod-web -n q06
kubectl get deploy,svc -n q06
```

The trap is the NAME used by the transformers. The `replicas` entry, both
patch targets and the `images` entry must say `web` - the ORIGINAL base name.
`namePrefix: prod-` is one of the last transformers to run, so at patch time
the object is still called `web`; targeting `prod-web` matches nothing.

One `patches:` list carries both patch flavours: a plain YAML document is a
strategic-merge patch (containers merge by the `name` key, so `web` keeps its
image and ports and only gains `resources`), while a `- op:` list is JSON6902
(the `/spec/ports/0/port` path swaps only the port, leaving `targetPort: 80`).

Use `commonLabels` for the label so `env=prod` lands on metadata, selectors
AND the pod template. Plain `labels:` with defaults skips the pod template,
which means the pods themselves never carry the label.

Never touch the base - every change lives in the overlay, and the grader
hash-checks the base files.


---

# Question 7 Answers - Repair a Broken Kustomization

## Question 7: Repair a Broken Kustomization

```bash
# let kustomize point at the first fault
kubectl kustomize /opt/course/7
# -> error: invalid Kustomization: json: unknown field "replica"

cat <<'EOF' > /opt/course/7/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: q07
resources:
- deployment.yaml
replicas:
- name: web
  count: 2
images:
- name: nginx
  newTag: "1.26"
commonLabels:
  team: blue
patches:
- patch: |-
    apiVersion: apps/v1
    kind: Deployment
    metadata:
      name: web
    spec:
      template:
        spec:
          containers:
          - name: web
            env:
            - name: LOG
              value: debug
EOF

kubectl kustomize /opt/course/7          # must render cleanly now
kubectl apply -k /opt/course/7
kubectl rollout status deployment/web -n q07
kubectl get endpoints web -n q07         # 2 addresses
```

Fault 1: `resources` lists `deploy.yaml` but the file on disk is
`deployment.yaml` - kustomize reports an evalsymlink/no-such-file failure.

Fault 2: the transformer key is misspelled `replica:` - kustomize fails the
schema check with `json: unknown field "replica"`, and the intended
`replicas: 2` never lands even if the build were lenient.

Fault 3: the patch targets Deployment `webapp` but the manifest defines `web`
- kustomize fails with `no resource matches strategic merge patch`. Patches
always match ORIGINAL resource names.

The workflow is: fix one fault, rerun `kubectl kustomize /opt/course/7`, read
the next error. It renders locally without touching the cluster, so it is both
the diagnosis tool and the regression check. The two manifests are
hash-checked - fixing them instead of the kustomization fails the grader.


---

# Question 8 Answers - Helm Template Render + Kustomize Apply

## Question 8: helm template + kustomize apply (No helm install)

```bash
mkdir -p /opt/course/8/base
helm template legacy exam/webchart --version 0.1.0 --namespace q08 \
  --set replicaCount=2 --set service.port=8080 > /opt/course/8/base/all.yaml

cat <<'EOF' > /opt/course/8/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base/all.yaml
namespace: q08
commonAnnotations:
  owner: platform
replicas:
- name: legacy-webchart
  count: 4
EOF

kubectl kustomize /opt/course/8 | grep -E 'replicas:|owner:'   # preview
kubectl apply -k /opt/course/8
kubectl get deploy,svc -n q08
helm list -n q08                                               # must be empty
```

`helm template` is pure rendering: it prints YAML to stdout and installs
NOTHING. The pipe into `base/all.yaml` turns the chart into a plain
multi-document manifest that kustomize can consume as a single resource.

`helm template --namespace` does not inject namespace fields into the output
of this chart, which is why the kustomization needs `namespace: q08` - that
is what actually lands every object in the right namespace.

`commonAnnotations` stamps `owner=platform` onto the metadata of all three
rendered objects (Deployment, Service, ConfigMap), and the `replicas`
transformer scales the rendered Deployment by its full name
`legacy-webchart`.

The proof of discipline is the last command: `helm list -n q08` stays empty
because no release metadata was ever stored. Applying through kustomize is
graded on both the rendered output and the live cluster.


---

# CKAD Targeted Lab - 7 - Question 9 Answers

## Question 9: Write a CRD with Schema, Defaults and Printer Columns

```bash
mkdir -p /opt/course/9

# the CRD - schema, default and printer columns all live in the v1 version
cat <<'EOF' > /opt/course/9/widget-crd.yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: widgets.q09.exam.example.com
spec:
  group: q09.exam.example.com
  names:
    plural: widgets
    singular: widget
    kind: Widget
    shortNames:
    - wd
  scope: Namespaced
  versions:
  - name: v1
    served: true
    storage: true
    subresources:
      status: {}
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
                minimum: 1
                maximum: 10
              color:
                type: string
                enum:
                - red
                - green
                - blue
                default: green
    additionalPrinterColumns:
    - name: Size
      type: integer
      jsonPath: .spec.size
    - name: Color
      type: string
      jsonPath: .spec.color
EOF

kubectl apply -f /opt/course/9/widget-crd.yaml

# w1: NO color - the API server defaults it to green on admission
cat <<'EOF' > /opt/course/9/w1.yaml
apiVersion: q09.exam.example.com/v1
kind: Widget
metadata:
  name: w1
  namespace: q09
spec:
  size: 3
EOF

cat <<'EOF' > /opt/course/9/w2.yaml
apiVersion: q09.exam.example.com/v1
kind: Widget
metadata:
  name: w2
  namespace: q09
spec:
  size: 5
  color: blue
EOF

kubectl apply -f /opt/course/9/w1.yaml -f /opt/course/9/w2.yaml

# confirm the default landed and the printer columns work
kubectl get wd -n q09
kubectl get widget w1 -n q09 -o jsonpath='{.spec.color}'

# prove the schema bites - both must FAIL, nothing gets persisted
cat <<'EOF' | kubectl apply --dry-run=server -f -
apiVersion: q09.exam.example.com/v1
kind: Widget
metadata:
  name: bad-size
  namespace: q09
spec:
  size: 11
  color: red
EOF
cat <<'EOF' | kubectl apply --dry-run=server -f -
apiVersion: q09.exam.example.com/v1
kind: Widget
metadata:
  name: bad-color
  namespace: q09
spec:
  size: 2
  color: purple
EOF
```

The CRD name must be `plural` + `.` + `group` exactly - `widgets.q09.exam.example.com` - or the API server rejects the CRD itself.

`default: green` sits on the color property next to `type` and `enum`, and it is applied by the API server during admission, so `w1` shows `green` even though the manifest never mentions the word.

The status subresource is one line - `subresources: {status: {}}` - and without it any future `kubectl patch --subresource=status` fails.

Printer columns are a list under `versions[0].additionalPrinterColumns`; each needs a `name`, a `type` and a `jsonPath` such as `.spec.size`, and they replace the default AGE column in `kubectl get` output.

The minimum/maximum bounds on `size` are enforced server-side, so `--dry-run=server` is enough to prove the rejection without creating anything.


---

# CKAD Targeted Lab - 7 - Question 10 Answers

## Question 10: Fix a Rejected CR, Then Query the API

```bash
# 1. apply and READ the three validation errors
kubectl apply -f /opt/course/10/orders-db.yaml
#   engine: Unsupported value: "postgresql": supported values: "postgres", "mysql", "mariadb"
#   storage: Invalid value: "10GB": spec.storage in body should match '^[0-9]+Gi$'
#   replicas: Invalid value: 0: spec.replicas in body should be greater than or equal to 1

# 2. fix THE FILE ITSELF - all three spec fields at once
cat <<'EOF' > /opt/course/10/orders-db.yaml
apiVersion: q10.exam.example.com/v1
kind: Database
metadata:
  name: orders-db
  namespace: q10
spec:
  engine: postgres
  storage: 10Gi
  replicas: 3
EOF

kubectl apply -f /opt/course/10/orders-db.yaml
kubectl get database orders-db -n q10

# 3. the allowed engine values, one per line, sorted (read from the CRD)
kubectl get crd databases.q10.exam.example.com \
  -o jsonpath='{.spec.versions[0].schema.openAPIV3Schema.properties.spec.properties.engine.enum[*]}' \
  | tr ' ' '\n' | sort > /opt/course/10/out/engines.txt

# 4. the API resources of the group
kubectl api-resources --api-group=q10.exam.example.com -o name > /opt/course/10/out/resources.txt

cat /opt/course/10/out/engines.txt    # mariadb / mysql / postgres
cat /opt/course/10/out/resources.txt  # databases.q10.exam.example.com

# prove the file is clean
kubectl apply --dry-run=server -f /opt/course/10/orders-db.yaml
```

The point of the exercise is reading API-server validation errors - every rejected field is listed with its rule, so one apply tells you all three fixes.

The file must be fixed, not worked around - the check re-applies the file with `--dry-run=server`, and patching only the live object would fail that.

`10Gi` satisfies the pattern `^[0-9]+Gi$` while `10GB` does not - the unit suffix is the trap.

The enum lives in the CRD under `spec.versions[0].schema.openAPIV3Schema.properties.spec.properties.engine.enum`, and `kubectl explain database.spec --api-version=q10.exam.example.com/v1` shows the same information in a friendlier form.

`api-resources` is cluster-scoped discovery, so it takes no `-n` flag, and for a CRD it prints the fully qualified name `databases.q10.exam.example.com`.


---

# CKAD Targeted Lab - 7 - Question 11 Answers

## Question 11: Drive an Operator Through Its CRD

```bash
# 1. discover the API the operator serves
kubectl api-resources --api-group=q11.exam.example.com
kubectl explain cert
kubectl explain cert.spec

# 2. create both Certs in q11 - api omits days on purpose
cat <<'EOF' | kubectl apply -f -
apiVersion: q11.exam.example.com/v1
kind: Cert
metadata:
  name: site
  namespace: q11
spec:
  hosts:
  - example.org
  - www.example.org
  days: 90
---
apiVersion: q11.exam.example.com/v1
kind: Cert
metadata:
  name: api
  namespace: q11
spec:
  hosts:
  - api.example.org
EOF

# 3. watch the operator reconcile (loop runs every 2s)
kubectl get certs -n q11 -w
kubectl get secret site-tls api-tls -n q11

# 4. write the phases file, sorted by name
mkdir -p /opt/course/11/out
kubectl get certs -n q11 \
  -o jsonpath='{range .items[*]}{.metadata.name}{" "}{.status.phase}{"\n"}{end}' \
  | sort > /opt/course/11/out/phases.txt

cat /opt/course/11/out/phases.txt    # api Ready / site Ready
```

The operator owns the status subresource - it patches `status.phase` via `--subresource=status`, so `status.phase` on the Cert is legitimate operator output, not something the candidate fabricates.

`api` never mentions `days`, but the CRD schema defaults it to 30, so after admission the live object carries `spec.days: 30` and the operator annotates `api-tls` with `exam/expires-days=30`.

Each Secret name is the Cert name plus `-tls`, and the `hosts` key holds the comma-joined host list - `example.org,www.example.org` for `site`.

Discovery commands are the intended entry point: `kubectl api-resources --api-group=q11.exam.example.com` lists `certs`, and `kubectl explain cert` renders the schema the API server actually serves.

The phases file is generated from live state and sorted - `api Ready` then `site Ready`.


---

# Q12 - Multi-stage build, non-root, push, deploy, serve (7 pts)

Namespace: `q12`. Workspace: `/opt/course/12`.

## Solution

Replace `/opt/course/12/Dockerfile` completely:

```dockerfile
FROM busybox:1.36 AS builder
RUN mkdir -p /out && echo "shipwright-q12" > /out/index.html

FROM busybox:1.36
RUN adduser -D -u 10001 web && mkdir -p /www
COPY --from=builder /out/index.html /www/index.html
USER 10001
CMD ["httpd", "-f", "-p", "8080", "-h", "/www"]
```

Build and push:

```bash
docker build -t localhost:5000/q12/app:v1 /opt/course/12
docker push localhost:5000/q12/app:v1
```

Deploy:

```bash
kubectl create deployment app -n q12 --image=localhost:5000/q12/app:v1 --replicas=2
kubectl set resources ... # not needed; expose port instead:
kubectl patch deployment app -n q12 --type=json \
  -p='[{"op":"add","path":"/spec/template/spec/containers/0/ports","value":[{"containerPort":8080}]}]'
kubectl expose deployment app -n q12 --port=80 --target-port=8080 --name=app
```

A plain manifest for the Deployment and Service is equally fine; what matters is: 2 replicas, container named `app`, container port 8080, Service port 80 to targetPort 8080.

## Verification mapping

| Check | Script | Pts | Evidence |
|---|---|---|---|
| 1 | q12_s1_validate_pushed.sh | 2 | `curl localhost:5000/v2/q12/app/tags/list` has "v1", manifest resolves with docker v2 + OCI Accept headers |
| 2 | q12_s2_validate_nonroot.sh | 2 | manifest walk (OCI index -> amd64 manifest) -> config blob -> `.config.User` is set, not 0/root |
| 3 | q12_s3_validate_multistage.sh | 1 | >= 2 `FROM` lines, first has `AS` |
| 4 | q12_s4_validate_deployed.sh | 1 | `readyReplicas == 2`, image `localhost:5000/q12/app:v1` |
| 5 | q12_s5_validate_serves.sh | 1 | from seeded `probe-pod`: wget of `http://app.q12.svc.cluster.local` returns `shipwright-q12` |

## Environment notes

Docker 29 pushes an OCI image index (with an attestation entry), so check 2 walks index -> amd64/linux image manifest -> config blob.
The minikube node pulls `localhost:5000/*` through the containerd mirror (`host.minikube.internal:5000`), bootstrapped idempotently by the setup job.


---

# Q13 - Build both tags, helm install v1, upgrade v2, rollback v1 (7 pts)

Namespace: `q13`. Workspaces: `/opt/course/13/v1`, `/opt/course/13/v2`.

## Solution

```bash
docker build -t localhost:5000/q13/web:v1 /opt/course/13/v1 && docker push localhost:5000/q13/web:v1
docker build -t localhost:5000/q13/web:v2 /opt/course/13/v2 && docker push localhost:5000/q13/web:v2

helm install web exam/webchart --version 0.1.0 -n q13 \
  --set image.repository=localhost:5000/q13/web --set image.tag=v1 --set replicaCount=2

helm upgrade web exam/webchart --version 0.1.0 -n q13 \
  --set image.repository=localhost:5000/q13/web --set image.tag=v2 --set replicaCount=2

helm rollback web 1 -n q13
```

Both Dockerfiles must serve on port 80: the webchart Service maps port 80 to targetPort 80, and the chart's Deployment declares containerPort 80. The seeded contexts already do exactly that.

## Verification mapping

| Check | Script | Pts | Evidence |
|---|---|---|---|
| 1 | q13_s1_validate_tag_v1.sh | 1 | registry `v2/q13/web/tags/list` contains "v1" |
| 2 | q13_s2_validate_tag_v2.sh | 1 | registry `v2/q13/web/tags/list` contains "v2" |
| 3 | q13_s3_validate_release.sh | 1 | `helm history web -n q13`: >= 3 revisions, newest deployed line contains "Rollback to 1" |
| 4 | q13_s4_validate_upgrade_happened.sh | 1 | `helm get values web --revision 2 -n q13` shows `tag: v2` under USER-SUPPLIED VALUES |
| 5 | q13_s5_validate_pods.sh | 1 | deployment `web-webchart` readyReplicas == 2 on `localhost:5000/q13/web:v1` |
| 6 | q13_s6_validate_serves_v1.sh | 2 | from seeded `probe-pod`: wget of `http://web-webchart.q13.svc.cluster.local` returns `shipwright-v1` |

## Environment notes

Setup registers the chart repo as `exam` (`helm repo add exam http://localhost:8879 --force-update`) using the shared `00_shared_charts.sh`.
History parsing uses plain helm table text: revision rows match `^[[:space:]]*[0-9]+[[:space:]]`, the deployed line is matched with `[[:blank:]]deployed[[:blank:]]`.


---

# Q14 - Default deny ALL ingress + minimal allows, proven in both directions (6 pts)

Namespace: `q14`.

## CNI deviation (verified live on kindnet)

The cluster CNI is minikube's default kindnet. Live testing showed:

- Ingress deny + ingress allows work reliably (8/8 positive flows, 0/8 negative flows).
- A default-deny EGRESS side breaks the required positive flows even with correct egress allow rules: kindnet treats return packets as egress of the responding pod, so the TCP handshake never completes. Candidates cannot reasonably fix this (they would need ingress allows on ephemeral ports).
- busybox 1.36 `nc -z` is unreliable in this environment (connects then races the close), and `nslookup` exits non-zero when the AAAA query returns NXDOMAIN even though the A answer is present.

Therefore the design is ingress-deny + ingress allows, and the grading accepts `policyTypes` with or without `Egress`. The db pod is seeded as a busybox httpd responder on port 5432 (the TCP-port semantics of the exercise are unchanged), and flows are probed with wget over pod IPs. The DNS check greps the nslookup output for an answer Address line instead of trusting the exit code.

## Solution

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny
  namespace: q14
spec:
  podSelector: {}
  policyTypes: ["Ingress"]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-web-to-api
  namespace: q14
spec:
  podSelector:
    matchLabels:
      app: api
  policyTypes: ["Ingress"]
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: web
    ports:
    - protocol: TCP
      port: 8080
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-api-to-db
  namespace: q14
spec:
  podSelector:
    matchLabels:
      app: db
  policyTypes: ["Ingress"]
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: api
    ports:
    - protocol: TCP
      port: 5432
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-dns
  namespace: q14
spec:
  podSelector:
    matchExpressions:
    - key: app
      operator: In
      values: [web, api]
  policyTypes: ["Ingress"]
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: kube-system
    ports:
    - protocol: UDP
      port: 53
    - protocol: TCP
      port: 53
```

Any policy name is accepted for the deny-all; the allows can live in one or several policies as long as the flows behave.

## Verification mapping

| Check | Script | Pts | Evidence |
|---|---|---|---|
| 1 | q14_s1_validate_default_deny.sh | 1 | some policy has empty podSelector, no ingress rules, policyTypes includes Ingress (Egress optional) |
| 2 | q14_s2_validate_web_api.sh | 2 | `exec deploy/web wget http://<api-pod-ip>:8080` succeeds within retries |
| 3 | q14_s3_validate_api_db.sh | 1 | `exec deploy/api wget http://<db-pod-ip>:5432` succeeds within retries |
| 4 | q14_s4_validate_denied.sh | 1 | gated on checks 2+3, then web->db and other->api fail on every attempt |
| 5 | q14_s5_validate_dns.sh | 1 | nslookup output from web contains an answer Address (not the :53 server line), within retries |

## Environment notes

All probes use pod IPs read via jsonpath so DNS is not a factor in checks 2 to 4.
Positives retry up to 10x sleep 3 (kindnet policy propagation), negatives require failure on every attempt of 3.


---

# Q15 - Fix CrashLoop while TIGHTENING security (6 pts)

Namespace: `q15`.

## Solution

The seeded Deployment fails for two stacked reasons, both visible from `kubectl logs deploy/locked -n q15`:

- `sh: can't create /tmp/state: Read-only file system` (readOnlyRootFilesystem blocks the state write)
- after that is fixed, busybox httpd cannot bind privileged port 80 as uid 1000

Fix: mount a writable `emptyDir` at `/tmp` and change the port to 8080, keeping (and extending) the hardening:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: locked
  namespace: q15
spec:
  replicas: 1
  selector:
    matchLabels:
      app: locked
  template:
    metadata:
      labels:
        app: locked
    spec:
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "echo ok > /tmp/state && httpd -f -p 8080 -h /tmp"]
        securityContext:
          runAsUser: 1000
          runAsNonRoot: true
          readOnlyRootFilesystem: true
          allowPrivilegeEscalation: false
          seccompProfile:
            type: RuntimeDefault
          capabilities:
            drop: ["ALL"]
        volumeMounts:
        - name: tmp
          mountPath: /tmp
      volumes:
      - name: tmp
        emptyDir: {}
```

## Verification mapping

| Check | Script | Pts | Evidence |
|---|---|---|---|
| 1 | q15_s1_validate_running_serving.sh | 2 | deployment available within 120s AND `exec deploy/locked wget http://127.0.0.1:8080/state` prints ok |
| 2 | q15_s2_validate_seccomp.sh | 1 | seccompProfile.type == RuntimeDefault (container or pod level) |
| 3 | q15_s3_validate_privesc.sh | 1 | allowPrivilegeEscalation == false |
| 4 | q15_s4_validate_caps.sh | 1 | capabilities.drop includes ALL |
| 5 | q15_s5_validate_not_weakened.sh | 1 | runAsUser 1000, runAsNonRoot true, readOnlyRootFilesystem true, privileged not true |

## Environment notes

Verified live: the seeded pod shows `Error`/`CrashLoopBackOff` with the read-only-filesystem log line, and the fixed manifest serves `/state` as uid 1000 with all caps dropped (ports above 1024 need no capabilities).
Checks read the Deployment spec (not live pods) so a candidate's manifest is graded even while rollout progresses; check 1 polls the live state.


---

# Q16 - Headless service + ephemeral debug on a shell-less pod (5 pts)

Namespace: `q16`.

## Solution

1. Headless service (a Service's clusterIP is immutable, so it must be deleted and recreated):

```bash
kubectl delete svc backend -n q16
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: backend
  namespace: q16
spec:
  clusterIP: None
  selector:
    app: backend
  ports:
  - name: http
    port: 8080
    targetPort: 8080
EOF
```

2. Ephemeral debug container (the `-c debugger` flag is what names it, otherwise kubectl generates `debugger-<suffix>`):

```bash
kubectl debug shellless -n q16 --image=busybox:1.36 --target=pause -c debugger \
  -- nslookup -type=SRV _http._tcp.backend.q16.svc.cluster.local
```

3. Capture the output. The debug container has no TTY, so the lookup output lands in the ephemeral container's logs:

```bash
kubectl logs shellless -n q16 -c debugger > /opt/course/16/out/q16-srv.txt
```

## Verified live SRV output format (busybox 1.36)

```
Server:		10.96.0.10
Address:	10.96.0.10:53

_http._tcp.backend.q16.svc.cluster.local	service = 0 33 8080 10-244-0-127.backend.q16.svc.cluster.local
_http._tcp.backend.q16.svc.cluster.local	service = 0 33 8080 10-244-0-116.backend.q16.svc.cluster.local
_http._tcp.backend.q16.svc.cluster.local	service = 0 33 8080 10-244-0-18.backend.q16.svc.cluster.local
```

Each backend pod IP appears in the canonical dashed form `<ip-with-dashes>.backend.q16.svc.cluster.local`.

## Verification mapping

| Check | Script | Pts | Evidence |
|---|---|---|---|
| 1 | q16_s1_validate_headless.sh | 2 | clusterIP None, selector app=backend, port named http on 8080, 3 ready endpoint IPs |
| 2 | q16_s2_validate_ephemeral.sh | 1 | ephemeralContainers has entry name=debugger, image contains busybox, targetContainerName=pause |
| 3 | q16_s3_validate_srv_file.sh | 2 | file contains every live pod IP in dashed canonical form; fallback accepted: references backend.q16.svc.cluster.local AND 8080 |

## Environment notes

The SRV record only exists because the service port is named `http` - that is the trap pairing with Q's headless requirement.
Live pod IPs are read via jsonpath at validation time, so the check follows pods that may have restarted.
The setup pre-pulls `registry.k8s.io/pause:3.9` on the node (`docker exec minikube crictl pull`) so the shell-less pod starts quickly.


---

# Q17 - RBAC + projected token with custom audience (5 pts)

Namespace: `q17`.

## Solution

```bash
kubectl create sa reader -n q17
kubectl create role cm-reader -n q17 --verb=get,list --resource=configmaps
kubectl create rolebinding cm-reader-binding -n q17 --role=cm-reader --serviceaccount=q17:reader
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: tokens
  namespace: q17
spec:
  serviceAccountName: reader
  containers:
  - name: main
    image: busybox:1.36
    command: ["sleep", "3600"]
    volumeMounts:
    - name: vault
      mountPath: /var/run/secrets/vault
  volumes:
  - name: vault
    projected:
      sources:
      - serviceAccountToken:
          audience: vault
          expirationSeconds: 3600
          path: vault-token
EOF
```

## Verification mapping

| Check | Script | Pts | Evidence |
|---|---|---|---|
| 1 | q17_s1_validate_rbac.sh | 2 | `kubectl auth can-i --as=system:serviceaccount:q17:reader`: get configmaps yes, list configmaps yes, delete configmaps no, get secrets no |
| 2 | q17_s2_validate_pod.sh | 0 | gate: pod tokens Running with SA reader; failures explain the root cause for checks 3+4 |
| 3 | q17_s3_validate_mount.sh | 1 | volume with projected serviceAccountToken path=vault-token, expirationSeconds=3600, mounted at /var/run/secrets/vault on container main |
| 4 | q17_s4_validate_token.sh | 2 | exec cat of /var/run/secrets/vault/vault-token, JWT payload decodes with "aud" containing vault and exp - iat == 3600 |

## Environment notes

`kubectl auth can-i` exits 1 on a "no" answer, so the validator captures output instead of trusting exit codes.
The JWT payload decode mirrors the 005 q11_s3 approach: cut -d. -f2 on the jumphost with tr/padding, plus in-pod busybox base64 fallbacks.
Verified live payload: `{"aud":["vault"],"exp":...,"iat":...,...}` with exp - iat exactly 3600.


---

