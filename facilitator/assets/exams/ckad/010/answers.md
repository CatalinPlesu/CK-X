# Exam 10 - Solutions

CKAD practice exam for the CK-X Simulator (Kubernetes 1.37).

Environment notes:

- All questions are solved on the main terminal `candidate@ckad8888`, there is no hopping between ssh instances.
- The Helm chart repository for Question 4 is served locally on `localhost:6000` with repo name `examcharts`.
- Helm 3.22 hides `pending-install` releases from the default `helm ls`. Use `helm ls --pending` or `helm ls -a` to find the broken release in Question 4.
- The cluster CNI (kindnet) does not enforce NetworkPolicies, so Question 13 is scored on the policy definition and on api still being reachable. External egress cannot be observed live in this environment.
- Verification uses `kubectl` and, where http is checked, `kubectl port-forward`, which works regardless of pod network routing from the terminal.
- For Question 17 the Services are NodePort Services and `/etc/hosts` maps `one.tea.local` and `two.tea.local` to the node IP, so the original curl verification works.

Quick reference: `k` is an alias for `kubectl`.

## Question 1 | ConfigMaps, Labels

Count the ConfigMaps with label purpose=cache in pine-project1 and write the number to `/course/1/cf-count`:

```bash
k -n pine-project1 get cm -l purpose=cache --no-headers | wc -l > /course/1/cf-count
cat /course/1/cf-count   # 14
```

Delete the expired ConfigMaps in pine-project2 using the same selector:

```bash
k -n pine-project2 get cm -l purpose=expired
k -n pine-project2 delete cm -l purpose=expired
k -n pine-project2 get cm -l purpose=expired   # No resources found
```

The ConfigMaps with other labels must stay, so never delete without a selector.

## Question 2 | Pods

Generate, edit the container name, and create:

```bash
k run pod1 --image=httpd:2-alpine --dry-run=client -oyaml > 2.yaml
# set containers[].name to pod1-container
k create -f 2.yaml
```

Write the status command file, for example with jsonpath:

```bash
echo 'kubectl -n default get pod pod1 -o jsonpath="{.status.phase}"' > /course/2/pod1-status-command.sh
sh /course/2/pod1-status-command.sh   # Running
```

`kubectl -n default describe pod pod1 | grep -i status:` works as well.

## Question 3 | Labels, Annotations

Label by selector, then annotate by the new label:

```bash
k -n oak label pod -l type=runner protected=true
k -n oak label pod -l type=worker protected=true
k -n oak annotate pod -l protected=true protected="do not delete this pod"
```

Alternatively use a set-based selector: `k -n oak label pod -l "type in (worker,runner)" protected=true`.

Pods with type test or messenger must not get the label, so always filter.

## Question 4 | Helm Management

The repo `examcharts` on `http://localhost:6000` is already configured. Inspect first:

```bash
helm -n birch ls
helm repo list
helm search repo examcharts/nginx --versions
```

Delete the first release:

```bash
helm -n birch uninstall internal-issue-report-apiv1
```

Upgrade the second release to the newest available chart version:

```bash
helm -n birch upgrade internal-issue-report-apiv2 examcharts/nginx
```

Install the apache release with two replicas via values:

```bash
helm show values examcharts/apache        # shows replicaCount: 1
helm -n birch install internal-issue-report-apache examcharts/apache --set replicaCount=2
```

Find and delete the broken release. With Helm 3.22 the default `helm ls` hides pending releases:

```bash
helm -n birch ls --pending                  # or: helm -n birch ls -a
helm -n birch uninstall internal-issue-report-daniel
```

Verify with `helm -n birch ls` and `k -n birch get deploy internal-issue-report-apache` (2/2 ready).

## Question 5 | CronJob, SecurityContext

Generate and adjust:

```bash
k -n aspen create cronjob aspen-beat --image=bash:5 --schedule="*/2 * * * *" \
  --dry-run=client -oyaml -- sh -c 'echo "beat $(date)"' > 5.yaml
```

Add the container name `beat` and both securityContexts:

```yaml
spec:
  jobTemplate:
    spec:
      template:
        spec:
          securityContext:                  # Pod level
            runAsNonRoot: true
            runAsUser: 1000
          containers:
          - command:
            - sh
            - -c
            - echo "beat $(date)"
            image: bash:5
            name: beat
            securityContext:                # container level
              allowPrivilegeEscalation: false
              readOnlyRootFilesystem: true
          restartPolicy: OnFailure
  schedule: '*/2 * * * *'
```

Apply with `k apply -f 5.yaml`. Pod level fields like runAsUser live in spec.securityContext, container only fields like allowPrivilegeEscalation live in the container securityContext.

## Question 6 | ReadinessProbe

```bash
k run pod6 --image=busybox:1 --dry-run=client -oyaml --command -- sh -c "touch /tmp/ready && sleep 1d" > 6.yaml
```

Add the probe:

```yaml
readinessProbe:
  exec:
    command:
    - cat
    - /tmp/ready
  initialDelaySeconds: 5
  periodSeconds: 10
```

Create with `k create -f 6.yaml`. After about 15 seconds `k get pod pod6` shows 1/1 Ready.

## Question 7 | HPA, API Deprecation

The file uses autoscaling/v2beta2, which is removed in Kubernetes 1.37. Fix the apiVersion:

```yaml
apiVersion: autoscaling/v2
```

Then update the bounds and add the memory metric:

```yaml
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: cherry-app
  minReplicas: 2
  maxReplicas: 5
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 50
  - type: Resource
    resource:
      name: memory
      target:
        type: Utilization
        averageUtilization: 80
```

Apply with `k apply -f /course/7/hpa.yaml` and verify with `k -n cherry get hpa`.

## Question 8 | Deployment, Rollouts

Inspect the state and history:

```bash
k -n aspen get deploy,pod | grep api-new-c32
k -n aspen rollout history deploy api-new-c32
k -n aspen rollout history deploy api-new-c32 --revision=5   # image ngnix:1-alpine, broken
k -n aspen rollout history deploy api-new-c32 --revision=4   # image nginx:1-alpine, good
```

Roll back to revision 4:

```bash
k -n aspen rollout undo deploy api-new-c32 --to-revision=4
```

Then `k -n aspen get deploy api-new-c32` shows 3/3 ready.

## Question 9 | Service misconfiguration

The Service has no endpoints because its selector points at `id: manager-api-deployment`, but the Pods carry `id=manager-api-pod`. Fix the selector:

```bash
k -n pine edit service manager-api-svc
# selector: id: manager-api-pod
```

Verify:

```bash
k -n pine get endpointslice -l kubernetes.io/service-name=manager-api-svc
kubectl -n pine port-forward service/manager-api-svc 15444:4444
curl -s localhost:15444        # Welcome to nginx!
```

## Question 10 | Service, Logs

Create Pod and Service:

```bash
k -n elm run project-plt-6cc-api --image=nginx:1-alpine --labels project=plt-6cc-api
k -n elm expose pod project-plt-6cc-api --name project-plt-6cc-svc --port 3333 --target-port 80
k -n elm get endpointslice -l kubernetes.io/service-name=project-plt-6cc-svc
```

Curl the Service through a port-forward and capture the response:

```bash
kubectl -n elm port-forward service/project-plt-6cc-svc 3333:80 > /dev/null 2>&1 &
curl -s localhost:3333 > /course/10/service_test.html
```

Capture the Pod logs showing the request:

```bash
k -n elm logs project-plt-6cc-api > /course/10/service_test.log
cat /course/10/service_test.log   # ... "GET / HTTP/1.1" 200 ...
```

## Question 11 | ConfigMap, Annotation

Create the ConfigMap from the existing values and annotate it:

```bash
k -n walnut create configmap walnut-config \
  --from-literal=greeting="Very well welcome to" \
  --from-literal=target="Team Cedar"
k -n walnut annotate configmap walnut-config exam.dojo/team=walnut
```

Then change the Deployment env vars to references:

```yaml
env:
- name: GREETING
  valueFrom:
    configMapKeyRef:
      name: walnut-config
      key: greeting
- name: TARGET
  valueFrom:
    configMapKeyRef:
      name: walnut-config
      key: target
```

Save with `k -n walnut edit deployment walnut-app`. The new Pod serves `Very well welcome to Team Cedar`.

## Question 12 | Storage, PV, PVC, Pod volume

The PV is cluster-scoped:

```yaml
kind: PersistentVolume
apiVersion: v1
metadata:
  name: maple-project-mapleflower-pv
spec:
  capacity:
    storage: 2Gi
  accessModes:
  - ReadWriteOnce
  hostPath:
    path: "/Volumes/Data"
```

The PVC must NOT set a storageClassName, otherwise it would not bind to the PV:

```yaml
kind: PersistentVolumeClaim
apiVersion: v1
metadata:
  name: maple-project-mapleflower-pvc
  namespace: maple
spec:
  accessModes:
  - ReadWriteOnce
  resources:
    requests:
      storage: 2Gi
```

Create both, check `k -n maple get pv,pvc` shows Bound, then create the Deployment with the volume:

```yaml
spec:
  template:
    spec:
      volumes:
      - name: data
        persistentVolumeClaim:
          claimName: maple-project-mapleflower-pvc
      containers:
      - image: httpd:2-alpine
        name: container
        volumeMounts:
        - name: data
          mountPath: /tmp/project-data
```

## Question 13 | NetworkPolicy

Create the policy with two egress rules (rules are OR connected):

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: np1
  namespace: cedar
spec:
  podSelector:
    matchLabels:
      id: frontend
  policyTypes:
  - Egress
  egress:
  - to:
    - podSelector:
        matchLabels:
          id: api
  - ports:
    - port: 53
      protocol: UDP
    - port: 53
      protocol: TCP
```

Apply with `k -f 13_np1.yaml create`. Putting the ports into the first rule would AND them together and break api access.

Note: this environment's CNI does not enforce NetworkPolicies, so the external timeout cannot be observed live. The api Pod must stay reachable after applying, which is verified.

## Question 14 | Secret, Secret-Volume, Secret-Env

Create both Secrets in willow:

```bash
k -n willow create secret generic secret1 --from-literal user=test --from-literal pass=pwd
k -n willow -f /course/14/secret2.yaml create
```

Copy and edit the Pod YAML:

```bash
cp /course/14/secret-handler.yaml /course/14/secret-handler-new.yaml
```

Add a secret volume and mount, plus the two env references:

```yaml
  volumes:
  - name: secret2-volume
    secret:
      secretName: secret2
  containers:
  - name: secret-handler
    ...
    volumeMounts:
    - name: secret2-volume
      mountPath: /tmp/secret2
    env:
    - name: SECRET1_USER
      valueFrom:
        secretKeyRef:
          name: secret1
          key: user
    - name: SECRET1_PASS
      valueFrom:
        secretKeyRef:
          name: secret1
          key: pass
```

Recreate the Pod:

```bash
k -f /course/14/secret-handler-new.yaml replace --force --grace-period=0
```

Verify with `k -n willow exec secret-handler -- env | grep SECRET1` and `k -n willow exec secret-handler -- cat /tmp/secret2/key`.

## Question 15 | ResourceQuota, LimitRange

The scale to 4 fails on the quota. Double the container resources and raise both constraints:

```bash
k -n cedar-limited edit deploy reporter
# resources requests and limits all to cpu 40m / memory 40Mi
k -n cedar-limited edit limitrange cedar-bounds
# max: cpu 40m, memory 40Mi
k -n cedar-limited edit resourcequota cedar-quota
# hard: requests.cpu 200m, requests.memory 200Mi (5 x 40m)
```

The math: 5 Pods at 40m/40Mi each need 200m/200Mi, which the quota must allow exactly. Speed the rollout up with `k -n cedar-limited rollout restart deploy reporter`.

## Question 16 | Logging sidecar

Copy and edit:

```bash
cp /course/16/cleaner.yaml /course/16/cleaner-new.yaml
```

Modern sidecars are init containers with restartPolicy Always:

```yaml
      initContainers:
      - name: init
        ...
      - name: logger-con
        image: busybox:1
        restartPolicy: Always
        command: ["sh", "-c", "tail -f /var/log/cleaner/cleaner.log"]
        volumeMounts:
        - name: logs
          mountPath: /var/log/cleaner
```

Apply with `k -f /course/16/cleaner-new.yaml apply`. Pods show 2/2 and the sidecar streams the log:

```bash
k -n fir logs deploy/cleaner -c logger-con
```

## Question 17 | Canary, Kustomize

tea-one is a pure bundler, so edit the replica counts in the Deployment files:

```bash
cd /course/17/tea-one
# deployment-current.yaml: replicas 3 -> 4
# deployment-canary.yaml:  replicas 1 -> 0
k -k . diff
k -k . apply
```

tea-two keeps replica counts in the prod overlay:

```bash
cd /course/17/tea-two/prod
# kustomization.yaml replicas: current 10 -> 8, canary 0 -> 2
k -k . diff
k -k . apply
```

Verify with `k -n tea-one get deploy` (4/0) and `k -n tea-two get deploy` (8/2), then hit the Services:

```bash
for i in $(seq 1 20); do curl -s http://one.tea.local:30020; done   # only current Pods
for i in $(seq 1 20); do curl -s http://two.tea.local:30030; done   # canary shows up ~20%
```

Traffic splits by Pod count because both Deployments share the Service selector, so the 8/2 ratio gives roughly 20% canary traffic.

## CKAD Tips

- The Kubernetes docs, Helm docs and the search are allowed in the exam. Practice finding examples fast.
- Use `k` as alias, use `--dry-run=client -oyaml` plus editing for anything non-trivial.
- Delete Pods fast with `k delete pod x --grace-period 0 --force`.
- Question order is not by difficulty, flag and skip anything slow.
- Do both simulators (A and B) and understand every solution, not just the commands.
