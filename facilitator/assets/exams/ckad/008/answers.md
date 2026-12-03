# CKAD Mega Lab - 8 (Full Circle) - Reference Answers

20 questions, 100 points, 120 minutes. All commands run on the jumphost as `candidate`.

## Q1 - Core pod + dry-run YAML (q01, 3 pts)

```bash
kubectl run core --image=nginx:1.27-alpine --restart=Never --dry-run=client -o yaml -n q01 > /opt/course/1/out/core.yaml
# add the env var, then:
kubectl apply -f /opt/course/1/out/core.yaml
```

Add under `spec.containers[0]`:

```yaml
env:
- name: APP_ENV
  value: prod
```

## Q2 - Previous logs + cluster-wide listing (q02, 4 pts)

```bash
kubectl logs flaky -n q02 --previous > /opt/course/2/out/prev-logs.txt
kubectl get pods -A --sort-by=.metadata.namespace -o custom-columns=NS:.metadata.namespace,NAME:.metadata.name,STATUS:.status.phase --no-headers \
  | awk '{print $1"/"$2" "$3}' > /opt/course/2/out/all-pods.txt
```

## Q3 - Three-container pod rebuild (q03, 6 pts)

Running pod specs cannot be edited - delete then recreate:

```bash
kubectl delete pod web -n q03
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: web
  namespace: q03
  labels:
    app: web
spec:
  volumes:
  - name: html
    emptyDir: {}
  initContainers:
  - name: init-html
    image: busybox:1.36
    command: ["sh","-c","echo init-done > /work-dir/index.html"]
    volumeMounts:
    - name: html
      mountPath: /work-dir
  containers:
  - name: web
    image: nginx:1.27
    ports:
    - containerPort: 80
    volumeMounts:
    - name: html
      mountPath: /usr/share/nginx/html
  - name: logger
    image: busybox:1.36
    command: ["sh","-c","while true; do date >> /data/ticks.log; sleep 2; done"]
    volumeMounts:
    - name: html
      mountPath: /data
EOF
kubectl exec web -n q03 -c web -- wget -q -O- http://127.0.0.1   # init-done
```

## Q4 - Rollout arc with revision rollback (q04, 6 pts)

```bash
kubectl -n q04 set image deployment/roll nginx=nginx:1.26
kubectl -n q04 rollout status deployment/roll
kubectl -n q04 set image deployment/roll nginx=nginx:1.91
kubectl -n q04 rollout status deployment/roll      # stuck - Ctrl-C
kubectl -n q04 rollout history deployment/roll
kubectl -n q04 rollout undo deployment/roll --to-revision=2
kubectl -n q04 rollout status deployment/roll
kubectl -n q04 rollout history deployment/roll --revision=2 > /opt/course/4/out/revision2.txt
```

## Q5 - Kustomize overlay with JSON6902 (q05, 5 pts)

`/opt/course/5/overlays/prod/kustomization.yaml`:

```yaml
resources:
- ../../base
namespace: q05
namePrefix: prod-
labels:
- includeSelectors: true
  includeTemplates: true
  pairs:
    env: prod
images:
- name: nginx
  newTag: "1.26"
replicas:
- name: web
  count: 3
patches:
- path: deployment.yaml
- target:
    kind: Service
    name: web
  patch: |-
    - op: replace
      path: /spec/ports/0/port
      value: 8080
```

`deployment.yaml` (strategic-merge, original name `web`):

```yaml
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
```

```bash
kubectl kustomize /opt/course/5/overlays/prod   # preview
kubectl apply -k /opt/course/5/overlays/prod
```

## Q6 - Job with completions/parallelism (q06, 6 pts)

```bash
kubectl create job batcher --image=busybox:1.36 -n q06 --dry-run=client -o yaml > job.yaml
```

Set under `spec:` of the Job: `completions: 5`, `parallelism: 2`, `backoffLimit: 2`, `activeDeadlineSeconds: 300`, container command `sh -c 'sleep 5; echo done'`, then `kubectl apply -f job.yaml` and wait for `kubectl get job batcher -n q06` to show `COMPLETIONS 5/5`.

## Q7 - CronJob + manual job (q07, 4 pts)

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: ticker
  namespace: q07
spec:
  schedule: "*/2 * * * *"
  startingDeadlineSeconds: 30
  successfulJobsHistoryLimit: 2
  failedJobsHistoryLimit: 1
  jobTemplate:
    spec:
      template:
        spec:
          containers:
          - name: tick
            image: busybox:1.36
            command: ["sh","-c","date; echo tick"]
          restartPolicy: Never
```

```bash
kubectl apply -f ticker.yaml
kubectl create job manual-tick --from=cronjob/ticker -n q07
kubectl -n q07 wait --for=condition=complete job/manual-tick
```

## Q8 - Taint / toleration / nodeSelector (q08, 4 pts)

```bash
NODE=$(kubectl get nodes -o jsonpath='{.items[0].metadata.name}')
kubectl label node $NODE disk=fast
kubectl taint node $NODE tier=frontend:PreferNoSchedule
```

Pod `t-pod` in q08: image `busybox:1.36`, command `sleep 3600`, plus:

```yaml
nodeSelector:
  disk: fast
tolerations:
- key: tier
  operator: Equal
  value: frontend
  effect: PreferNoSchedule
```

## Q9 - ConfigMap custom key, env + volume (q09, 4 pts)

```bash
kubectl create configmap appconf --from-file=settings=/opt/course/9/settings.conf -n q09
```

Pod `cm-user` (nginx:1.27-alpine, `sleep 3600`) with:

```yaml
env:
- name: APP_MODE
  valueFrom:
    configMapKeyRef:
      name: appconf
      key: settings
volumeMounts:
- name: conf
  mountPath: /etc/app
volumes:
- name: conf
  configMap:
    name: appconf
```

Verify: `kubectl exec cm-user -n q09 -- printenv APP_MODE` and `cat /etc/app/settings`.

## Q10 - Secret + SA + projected vault token (q10, 6 pts)

```bash
kubectl create secret generic api-creds --from-literal=API_KEY=LmLHbYhsgWZwNifiqaRorH8T -n q10
kubectl create serviceaccount vault-reader -n q10
```

Pod `tokens`: SA `vault-reader`, env from secret, plus:

```yaml
volumes:
- name: vault
  projected:
    sources:
    - serviceAccountToken:
        audience: vault
        expirationSeconds: 3600
        path: vault-token
containers:
- name: app
  image: busybox:1.36
  command: ["sh","-c","sleep 3600"]
  env:
  - name: API_KEY
    valueFrom:
      secretKeyRef:
        name: api-creds
        key: API_KEY
  volumeMounts:
  - name: vault
    mountPath: /var/run/secrets/vault
```

Pod `isolated`: same image/command, `automountServiceAccountToken: false`.
Verify: `kubectl exec tokens -n q10 -- cat /var/run/secrets/vault/vault-token | cut -d. -f2 | base64 -d 2>/dev/null` shows `"aud":["vault"]`.

## Q11 - LimitRange + ResourceQuota (q11, 5 pts)

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: mem-range
  namespace: q11
spec:
  limits:
  - type: Container
    min: {memory: 100Mi}
    max: {memory: 500Mi}
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: team-quota
  namespace: q11
spec:
  hard:
    requests.cpu: "1"
    requests.memory: 1Gi
    limits.cpu: "2"
    limits.memory: 2Gi
```

Pod `fit` with requests `cpu: 100m`/`memory: 250Mi`, limits `cpu: 200m`/`memory: 500Mi`.
Pod `fat` (requests 2 cpu / 3Gi, limits 3 cpu / 4Gi) is rejected:

```bash
kubectl apply -f fat.yaml 2> /opt/course/11/out/rejected.txt   # exceeded quota
```

## Q12 - Fix the broken lockdown manifest (q12, 5 pts)

Edit `/opt/course/12/lockdown.yaml`: `replicas: 2` and container-level:

```yaml
securityContext:
  runAsUser: 101
  runAsNonRoot: true
  allowPrivilegeEscalation: false
  readOnlyRootFilesystem: true
  capabilities:
    drop: ["ALL"]
    add: ["NET_ADMIN"]
```

```bash
kubectl apply --dry-run=server -f /opt/course/12/lockdown.yaml   # prove the file
kubectl apply -f /opt/course/12/lockdown.yaml
```

## Q13 - Probe repair (q13, 5 pts)

```bash
kubectl -n q13 patch deployment api --type=json -p='[
 {"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/port","value":80},
 {"op":"add","path":"/spec/template/spec/containers/0/livenessProbe","value":{"exec":{"command":["ls","/"]},"initialDelaySeconds":5,"periodSeconds":5}}
]'
kubectl -n q13 rollout status deployment/api
```

(readinessProbe keeps `initialDelaySeconds: 5`.)

## Q14 - Probe triage + crashloop fix (q14, 6 pts)

```bash
kubectl get pods -A   # restart counts expose the broken probes
printf 'qa/probe-bad-1\nproduction/probe-bad-2\n' > /opt/course/14/out/unhealthy.txt
kubectl -n qa patch deployment payments -p '{"spec":{"template":{"spec":{"containers":[{"name":"pay","command":["sh","-c","sleep 3600"]}]}}}}'
kubectl -n qa rollout status deployment/payments
```

## Q15 - Headless SRV via ephemeral container (q15, 5 pts)

```bash
kubectl -n q15 delete svc backend
kubectl -n q15 apply -f - <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: backend
  namespace: q15
spec:
  clusterIP: None
  selector:
    app: backend
  ports:
  - name: http
    port: 8080
EOF
kubectl debug shellless -n q15 --image=busybox:1.36 --target=pause -c debugger -- \
  nslookup -type=SRV _http._tcp.backend.q15.svc.cluster.local
kubectl logs shellless -n q15 -c debugger > /opt/course/15/out/q15-srv.txt
```

## Q16 - Services + path-routed Ingress (q16, 6 pts)

```bash
kubectl -n q16 expose deployment web --name=web-svc --port=6262 --target-port=http  # then edit name http if needed
kubectl -n q16 expose deployment api --name=api-svc --port=80 --target-port=http
```

Ingress `edge` (networking.k8s.io/v1, ingressClassName nginx, host shop.local):

```yaml
rules:
- host: shop.local
  http:
    paths:
    - path: /
      pathType: Prefix
      backend:
        service:
          name: web-svc
          port: {number: 6262}
    - path: /api
      pathType: Prefix
      backend:
        service:
          name: api-svc
          port: {number: 80}
```

Verify: `kubectl get endpoints web-svc -n q16` shows 2 addresses.

## Q17 - Default-deny NetworkPolicy with proofs (q17, 6 pts)

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: api-deny
  namespace: q17
spec:
  podSelector:
    matchLabels: {app: api}
  policyTypes: [Ingress, Egress]
  ingress: []
  egress:
  - to:
    - namespaceSelector:
        matchLabels: {kubernetes.io/metadata.name: kube-system}
      podSelector:
        matchLabels: {k8s-app: kube-dns}
    ports:
    - {protocol: UDP, port: 53}
    - {protocol: TCP, port: 53}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: api-allow
  namespace: q17
spec:
  podSelector:
    matchLabels: {app: api}
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels: {access: granted}
    ports:
    - {protocol: TCP, port: 80}
```

Prove: `kubectl exec allowed-client -n q17 -- wget -q -T 5 -O- http://api` succeeds; same from `blocked-client` times out.

## Q18 - Helm Bitnami: repo, values, install, upgrade, stuck release (q18, 5 pts)

```bash
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update
helm show values bitnami/nginx > /opt/course/18/out/values.txt
helm install webapp bitnami/nginx -n q18 --set replicaCount=3
kubectl -n q18 rollout status deployment/webapp-nginx
helm upgrade webapp bitnami/nginx -n q18 --set replicaCount=5
kubectl -n q18 rollout status deployment/webapp-nginx
helm list -n q18 | grep stuck-release > /opt/course/18/out/pending.txt   # stuck-release  pending-install
```

## Q19 - Helm rollback + PV/PVC repair (q19, 4 pts)

```bash
helm -n q19 history shop                    # rev1 ok, rev2 broken-404
helm rollback shop 1 -n q19
kubectl -n q19 rollout status deployment/shop-shop
# fix /opt/course/19/data-pvc.yaml: storageClassName: fast -> manual
kubectl apply -f /opt/course/19/data-pvc.yaml
kubectl get pvc data-pvc -n q19             # Bound
```

Pod `archiver`: busybox:1.36, `sleep 3600`, PVC `data-pvc` at `/data`; then
`kubectl exec archiver -n q19 -- sh -c 'echo q19-ok > /data/archived.txt'`.

## Q20 - Widget CRD from schema (q20, 5 pts)

```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: widgets.example.com
spec:
  group: widgets.example.com
  scope: Namespaced
  names:
    plural: widgets
    singular: widget
    kind: Widget
    shortNames: [wd]
  versions:
  - name: v1
    served: true
    storage: true
    subresources:
      status: {enabled: true}
    additionalPrinterColumns:
    - name: SIZE
      type: integer
      jsonPath: .spec.size
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            required: [name]
            properties:
              name:
                type: string
              size:
                type: integer
                default: 3
              color:
                type: string
                enum: [red, green, blue]
          status:
            type: object
```

```bash
kubectl apply -f /opt/course/20/widgets-crd.yaml
kubectl apply -f - <<'EOF'
apiVersion: widgets.example.com/v1
kind: Widget
metadata:
  name: w1
  namespace: q20
spec:
  name: alpha
  size: 5
---
apiVersion: widgets.example.com/v1
kind: Widget
metadata:
  name: w2
  namespace: q20
spec:
  name: beta
EOF
kubectl get widgets -n q20 > /opt/course/20/out/widgets.txt   # SIZE column shows 5 and 3
```
