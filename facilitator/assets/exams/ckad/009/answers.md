# Exam 9 - Solutions

CKAD practice exam for the CK-X Simulator (Kubernetes 1.37).

Environment notes:

- All questions are solved on the main terminal `candidate@ckad9999`, there is no hopping between ssh instances.
- The local registry for Question 11 is `localhost:5000`.
- Question 12 scores the Ingress resource itself (class, paths, backends) because this environment has no live ingress controller.
- Verification uses `kubectl` and, where http is checked, `kubectl port-forward`, which works regardless of pod network routing from the terminal.

Quick reference: `k` is an alias for `kubectl`.

## Question 1 | Namespaces

Save the list of all Namespaces to `/course/1/namespaces`:

```bash
k get ns > /course/1/namespaces
```

Verify the content:

```bash
cat /course/1/namespaces
```

The file should contain a table with a NAME column and all namespaces, extra columns like STATUS or AGE are fine.

## Question 2 | Requests and Limits, ServiceAccount

Start from a generated template:

```bash
k -n neptune create deploy neptune-10ab --replicas=3 --image=httpd:2-alpine --dry-run=client -oyaml > 2.yaml
```

Edit `2.yaml` and make the required changes:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: neptune-10ab
  name: neptune-10ab
  namespace: neptune
spec:
  replicas: 3
  selector:
    matchLabels:
      app: neptune-10ab
  template:
    metadata:
      labels:
        app: neptune-10ab
    spec:
      serviceAccountName: neptune-sa-v2  # add
      containers:
      - image: httpd:2-alpine
        name: neptune-pod-10ab           # change
        resources:                       # add
          limits:                        # add
            memory: 50Mi                 # add
          requests:                      # add
            memory: 20Mi                 # add
```

Because the Namespace is already set in the YAML we don't have to pass it to kubectl create:

```bash
k create -f 2.yaml
```

Verify all Pods are running:

```bash
k -n neptune get pod | grep neptune-10ab
```

## Question 3 | Job

Generate a Job template and store it at the requested location:

```bash
k -n neptune create job neb-new-job --image=busybox:1 --dry-run=client -oyaml -- sh -c "sleep 2 && echo done" > /course/3/job.yaml
```

Edit `/course/3/job.yaml`:

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: neb-new-job
  namespace: neptune
spec:
  completions: 3                  # add
  parallelism: 2                  # add
  template:
    metadata:
      labels:                     # add
        id: awesome-job           # add
    spec:
      containers:
      - command:
        - sh
        - -c
        - sleep 2 && echo done
        image: busybox:1
        name: neb-new-job-container   # update
        resources: {}
      restartPolicy: Never
```

Create the Job:

```bash
k -f /course/3/job.yaml create
```

Check the Job history, at most two Pods run in parallel but three in total:

```bash
k -n neptune get pod,job | grep neb-new-job
```

The describe output shows two Pods created at the same time and the third one afterwards:

```bash
k -n neptune describe job neb-new-job
```

## Question 4 | Blue Green Deployment

Blue-green deployment runs two versions side by side (blue and green) and switches all traffic from one to the other at once by repointing the Service.

Update the image of web-green:

```bash
k -n venus set image deployment web-green nginx=nginx:1.31-alpine
```

Services always point to Pods via labels, not to the Deployments directly, so check the Pod labels first:

```bash
k -n venus get deploy web-blue -oyaml | grep -A2 "labels:"
```

web-blue Pods carry `app: web` plus `version: blue`, web-green Pods carry `app: web` plus `version: green`.

Point the Service to blue by adding `version: blue` to its selector:

```bash
k -n venus edit service web-svc
```

```yaml
  selector:
    app: web
    version: blue     # ADD
```

We add `version: blue` in addition to the existing `app: web` selector so requests really only reach the blue app.

## Question 5 | ServiceAccount, Secret

Secrets are not created automatically for ServiceAccounts, but a Secret can be attached by setting the correct annotation, which was done in the setup.

List the Secrets and find the one that belongs to the ServiceAccount:

```bash
k -n neptune get sa
k -n neptune get secrets
```

The right Secret has type `kubernetes.io/service-account-token` and the annotation `kubernetes.io/service-account.name: neptune-sa-v2`:

```bash
k -n neptune get secret neptune-secret-1 -o yaml
```

Write the base64 decoded token to the requested file:

```bash
k -n neptune get secret neptune-secret-1 -ojsonpath='{.data.token}' | base64 -d > /course/5/token
```

A common mistake is saving the still base64 encoded value, the file must contain the decoded JWT.

## Question 6 | Rolling Update Strategy

`maxSurge` controls how many Pods may exist above the desired count during a rollout, `maxUnavailable` how many may be missing.

We need 2 surge and 0 unavailable:

```bash
k -n mercury edit deploy cassini
```

```yaml
  strategy:
    rollingUpdate:
      maxSurge: 2         # UPDATE
      maxUnavailable: 0   # UPDATE
    type: RollingUpdate
```

Saving this alone does not trigger a rollout because the Pod template has not changed yet.

Bump the env variable to trigger the rollout:

```yaml
      containers:
      - env:
        - name: APP_VERSION
          value: "2"       # UPDATE
```

Watch it finish and check the Pods:

```bash
k -n mercury rollout status deploy cassini
k -n mercury get pod
```

## Question 7 | Pods, Namespaces

The Pod name is unknown, so search for the system name in Pod annotations:

```bash
k -n saturn get pod -o yaml | grep my-happy-shop -A10
```

We see the webserver we are looking for is `webserver-sat-003`.

Export it to a file and edit:

```bash
k -n saturn get pod webserver-sat-003 -o yaml > 7.yaml
vim 7.yaml
```

Change the Namespace to `neptune` and also remove the `status:` section, the token volume, the token volumeMount and the `nodeName`, else the new Pod won't start:

```yaml
apiVersion: v1
kind: Pod
metadata:
  annotations:
    description: this is the server for the E-Commerce System my-happy-shop
  labels:
    id: webserver-sat-003
  name: webserver-sat-003
  namespace: neptune                   # new namespace here
spec:
  containers:
  - image: nginx:1-alpine
    imagePullPolicy: IfNotPresent
    name: webserver-sat
  restartPolicy: Always
```

Create it in the new Namespace and delete the original:

```bash
k -n neptune create -f 7.yaml
k -n saturn delete pod webserver-sat-003 --force --grace-period=0
```

Confirm only one is running:

```bash
k get pod -A | grep webserver-sat-003
```

## Question 8 | Startup Probes

`livenessProbe` and `readinessProbe` run continuously, a `startupProbe` only runs during container startup and blocks the other probes until it succeeds.

Add the startupProbe:

```bash
k -n ceres edit deploy slow-starter
```

```yaml
        name: nginx
        startupProbe:                # ADD
          httpGet:                   # ADD
            path: /                  # ADD
            port: 80                 # ADD
          initialDelaySeconds: 10    # ADD
```

Adding the probe causes a new rollout, the new Pod stays 0/1 until the startup probe succeeds:

```bash
k -n ceres get deploy,pod
```

## Question 9 | Pod -> Deployment

Copy the Pod template to the requested target file and convert it into a Deployment by moving the Pod `metadata:` and `spec:` into the Deployment `template:`:

```bash
cp /course/9/holy-api-pod.yaml /course/9/holy-api-deployment.yaml
vim /course/9/holy-api-deployment.yaml
```

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: holy-api
  namespace: pluto
spec:
  replicas: 3
  selector:
    matchLabels:
      id: holy-api
  template:
    metadata:
      labels:
        id: holy-api
    spec:
      containers:
      - env:
        - name: CACHE_KEY_1
          value: "b&MTCi0=[T66RXm!jO@"
        - name: CACHE_KEY_2
          value: "PCAILGej5Ld@Q%{Q1=#"
        - name: CACHE_KEY_3
          value: "2qz-]2OJlWDSTn_;RFQ"
        image: nginx:1-alpine
        name: holy-api-container
        securityContext:                   # add
          allowPrivilegeEscalation: false  # add
          privileged: false                # add
        volumeMounts:
        - mountPath: /cache1
          name: cache-volume1
        - mountPath: /cache2
          name: cache-volume2
        - mountPath: /cache3
          name: cache-volume3
      volumes:
      - emptyDir: {}
        name: cache-volume1
      - emptyDir: {}
        name: cache-volume2
      - emptyDir: {}
        name: cache-volume3
```

To indent multiple lines in vim set the shiftwidth using `:set shiftwidth=2`, mark lines with `Shift v`, then press `>` or `<`.

Create the Deployment, confirm it is running, then delete the single Pod:

```bash
k -f /course/9/holy-api-deployment.yaml create
k -n pluto get pod | grep holy
k -n pluto delete pod holy-api --force --grace-period=0
```

## Question 10 | Debug Container

The Pod shows as Running but the RESTARTS column tells us it has crashed before.

`k logs` only shows what the current container wrote so far, use `--previous` to get the logs of the crashed container:

```bash
k -n triton logs mystery-pod
k -n triton logs mystery-pod --previous
```

Save the error line to the requested file:

```bash
k -n triton logs mystery-pod --previous > /course/10/error.log
```

Add an ephemeral debug container. The `-c debugger` sets the exact container name, `--` separates the container command:

```bash
k -n triton debug pod/mystery-pod -c debugger --image=bash:5 -- sleep 30d
```

The `-- sleep 30d` keeps the container alive after we detach so it stays attached to the Pod.

Confirm the ephemeral container is now in the Pod spec:

```bash
k -n triton get pod mystery-pod -oyaml
```

## Question 11 | Working with Containers

Dockerfile: list of commands from which an Image can be built.
Image: binary file which includes all data/requirements to be run as a Container.
Container: running instance of an Image.
Registry: place where we can push/pull Images to/from.

Create a backup and add the ENV line:

```bash
cp /course/11/image/Dockerfile /course/11/image/Dockerfile_bak
vim /course/11/image/Dockerfile
```

```dockerfile
# build container stage 1
FROM docker.io/library/alpine:3
WORKDIR /src
COPY . .

# app container stage 2
FROM docker.io/library/alpine:3
COPY --from=0 /src/app app

# CHANGE NEXT LINE
ENV SUN_CIPHER_ID=5b9c1065-e39d-4a43-a04a-e59bcea3e03f

CMD ["./app"]
```

Build and push the image, the local registry listens on `localhost:5000`:

```bash
cd /course/11/image
docker build -t localhost:5000/sun-cipher:v1 .
docker push localhost:5000/sun-cipher:v1
```

Run a detached container from the image:

```bash
docker run -d --name sun-cipher localhost:5000/sun-cipher:v1
docker ps
```

Save the container logs to the requested file:

```bash
docker logs sun-cipher > /course/11/logs
```

The archive `/course/11/container.tar.gz` was exported with `docker save`, load it into the local image store:

```bash
docker load -i /course/11/container.tar.gz
docker image ls sun-static
```

The name and tag come from what was recorded in the archive at save time, here `sun-static:v1`.

## Question 12 | Ingress

Adaptation note: this environment has no live ingress controller, scoring checks the Ingress resource itself (class, paths and backends), not a live request.

Find the IngressClass name we need for our Ingress spec:

```bash
k get ingressclass
```

The class is `traefik`. Check the existing Services, one runs on port 80 and the other on 8080:

```bash
k -n titan get deploy,svc
```

Create the Ingress:

```bash
vim 12.yaml
```

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: titan-ing
  namespace: titan
spec:
  ingressClassName: traefik    # discovered above
  rules:
  - http:
      paths:
      - path: /app1            # first path
        pathType: Prefix
        backend:
          service:
            name: app1         # service on port 80
            port:
              number: 80
      - path: /app2            # second path
        pathType: Prefix
        backend:
          service:
            name: app2
            port:
              number: 8080     # app2 Service listens on 8080, not 80
```

Apply it:

```bash
k apply -f 12.yaml
```

## Question 13 | Storage, StorageClass, PVC

Create the StorageClass:

```bash
vim 13_sc.yaml
```

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: moon-retain
provisioner: moon-retainer
reclaimPolicy: Retain
```

```bash
k -f 13_sc.yaml create
```

Create the PersistentVolumeClaim:

```bash
vim 13_pvc.yaml
```

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: moon-pvc-126               # name as requested
  namespace: moon                  # important
spec:
  accessModes:
    - ReadWriteOnce                # RWO
  resources:
    requests:
      storage: 3Gi                 # size
  storageClassName: moon-retain    # uses our new storage class
```

```bash
k -f 13_pvc.yaml create
```

The PVC stays Pending because the provisioner does not exist yet, describe it and copy the event message:

```bash
k -n moon describe pvc moon-pvc-126
```

Write the message mentioning the external provisioner `moon-retainer` into `/course/13/pvc-126-reason`.

## Question 14 | Service ClusterIP -> NodePort

A NodePort Service lies on top of a ClusterIP one, making the Service reachable on the node IPs.

Change the Service type and set the port:

```bash
k -n jupiter edit service jupiter-crew-svc
```

```yaml
spec:
  ports:
  - name: 8080-80
    port: 8080
    protocol: TCP
    targetPort: 80
    nodePort: 30100             # add the nodePort
  selector:
    id: jupiter-crew
  type: NodePort                # change type
```

Check the Service type was updated:

```bash
k -n jupiter get svc
```

The PORT(S) column should show `8080:30100/TCP`, which makes the apache reachable on port 30100 on the internal and external IP of every node.

## Question 15 | ConfigMap, ConfigMap-Volume

The web-moon Pods are stuck because the volume's ConfigMap is missing:

```bash
k -n moon describe pod -l app=web-moon | grep FailedMount
```

Create the missing ConfigMap, it is important to set the key to `index.html`:

```bash
k -n moon create configmap configmap-web-moon-html --from-file=index.html=/course/15/web-moon.html
```

The key becomes the filename when mounted, so the nginx Pods will serve `/usr/share/nginx/html/index.html`.

Restart the rollout so the Pods pick it up and check they get ready:

```bash
k -n moon rollout restart deploy web-moon
k -n moon rollout status deploy web-moon
```

Test with curl through a port-forward, which works from the terminal regardless of pod network routing:

```bash
k -n moon port-forward deploy/web-moon 18080:80 &
curl http://localhost:18080
kill %1
```

## Question 16 | Image Pull Policy, Pod Termination

`imagePullPolicy` can be `Always` (pull on every Pod start), `IfNotPresent` (pull only if missing on the node) or `Never` (don't pull, fail if not present).

Check the current state first:

```bash
k -n titan get deploy harvester -oyaml
```

Both containers use `imagePullPolicy: Always` and the Pod keeps the default `terminationGracePeriodSeconds: 30`.

Adjust the configuration:

```bash
k -n titan edit deploy harvester
```

```yaml
      containers:
      - image: nginx:1-alpine
        imagePullPolicy: IfNotPresent    # UPDATE
        name: nginx
      initContainers:
      - name: harvester-side
        image: bash:5
        imagePullPolicy: Never           # UPDATE
      terminationGracePeriodSeconds: 60  # UPDATE
```

Saving causes the Deployment to roll out a new Pod, the 2/2 READY confirms sidecar and app container are up with the new policies:

```bash
k -n titan get pod
```

## Question 17 | InitContainer

Copy the template and add the InitContainer:

```bash
cp /course/17/test-init-container.yaml 17.yaml
vim 17.yaml
```

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: test-init-container
  namespace: mars
spec:
  replicas: 1
  selector:
    matchLabels:
      id: test-init-container
  template:
    metadata:
      labels:
        id: test-init-container
    spec:
      volumes:
      - name: web-content
        emptyDir: {}
      initContainers:                                  # initContainer start
      - name: init-con
        image: busybox:1
        command: ['sh', '-c', 'echo "check this out!" > /tmp/web-content/index.html']
        volumeMounts:
        - name: web-content
          mountPath: /tmp/web-content                  # initContainer end
      containers:
      - image: nginx:1-alpine
        name: nginx
        volumeMounts:
        - name: web-content
          mountPath: /usr/share/nginx/html
        ports:
        - containerPort: 80
```

Create the Deployment:

```bash
k -f 17.yaml create
```

Test through a port-forward:

```bash
k -n mars port-forward deploy/test-init-container 18081:80 &
curl http://localhost:18081
kill %1
```

The response should be `check this out!`.
