# Running CK-X against an existing minikube cluster

Upstream CK-X starts its own nested `k3d` cluster in the `k8s-api-server` container.
This checkout is wired to use the minikube profile that already runs on the host instead.

Everything else (web UI, VNC desktop, jumphost terminal, facilitator grading, Redis) is unchanged.

## What was changed

- The `k8s-api-server` service was removed from `docker-compose.yaml`.
- The `jumphost` container mounts `.kube/minikube-kubeconfig` read-only at `/home/candidate/.kube/kubeconfig`.
- The `jumphost` joins the external `minikube` docker network, so it can reach the API server at `https://192.168.49.2:8443`.
- `jumphost/scripts/prepare-exam-env.sh` no longer creates a cluster. It waits for minikube and records the namespaces created by the lab.
- `jumphost/scripts/cleanup-exam-env.sh` no longer deletes a cluster. It removes only the namespaces the lab created, leaving minikube and any unrelated namespaces alone.
- `scripts/setup-minikube-kubeconfig.sh` generates a self-contained kubeconfig from the running minikube profile.
- `compose-deploy.sh` now generates the kubeconfig, verifies jumphost connectivity, and no longer waits for k3d.

## Prerequisites

- Docker with Compose v2.
- A running minikube profile at `https://<node-ip>:8443` (the default `minikube` profile works).
- `kubectl` and `minikube` on the host.
- Port `30080` free.

## Start

```bash
./scripts/setup-minikube-kubeconfig.sh
docker compose up -d --build
```

Then open `http://localhost:30080`.

`./compose-deploy.sh` does both steps and prints a summary, but it also tries to open a browser.

## How to work in the exam

1. Open the exam in the browser and switch to the VNC desktop.
2. Open a terminal on the desktop.
3. Connect to the exam machine:

   ```bash
   ssh candidate@ckad9999
   ```

   The account has an empty password, so press Enter when prompted.
4. Run `kubectl`, `helm`, `kustomize`, and `docker` on `ckad9999`.

Grading runs from the facilitator over SSH into the same jumphost, so it validates exactly what you did there.

## Regenerate the kubeconfig

The kubeconfig embeds client certificates and the minikube node IP.
Regenerate it whenever minikube is recreated, upgraded, or gets a new IP:

```bash
./scripts/setup-minikube-kubeconfig.sh
docker compose restart jumphost facilitator
```

Use a different profile with:

```bash
MINIKUBE_PROFILE=myprofile ./scripts/setup-minikube-kubeconfig.sh
```

## Stop

```bash
docker compose down --remove-orphans
```

This stops the simulator only.
Minikube keeps running.

## Shared-cluster caveats

CK-X labs assume they own the cluster.
Running them against a shared minikube has two consequences:

- Lab setup scripts may delete and recreate namespaces with generic names.
  `ckad-001` uses `dev`, `networking`, `storage-test`, `troubleshooting`, `web`, and `workloads`.
  `ckad-002` uses its own set (`core-concepts`, `pod-concepts`, `services`, and so on).
  Do not keep personal workloads in namespaces with those names.
- Cluster-scoped objects created by a candidate (for example PersistentVolumes and StorageClasses) are not tracked by the cleanup snapshot.
  Lab setup scripts delete the ones they care about before each run, so this is cosmetic rather than breaking.

Namespaces that exist before a lab is prepared are captured in a snapshot and never deleted by cleanup.

## Troubleshooting

Check that the jumphost can see the cluster:

```bash
docker compose exec -e KUBECONFIG=/home/candidate/.kube/kubeconfig jumphost kubectl get nodes
```

Check the generated kubeconfig:

```bash
grep server: .kube/minikube-kubeconfig
```

If the server is unreachable, confirm minikube is up and the node IP still matches:

```bash
minikube status
minikube ip
```

### New pods stuck in ContainerCreating with "no IPs available"

kindnet's CNI plugin tracks pod IPs in a SQLite db on the node
(`/var/lib/cni-kindnet/cni.db`). Rows for pods that died without a clean CNI
DEL (namespace teardowns, crashloop churn) are never removed, so after enough
exam runs the /24 pod CIDR looks exhausted even though only a few IPs are in
use. Symptoms: every new pod fails sandbox creation with
`plugin type="cni-kindnet" ... no IPs available`, and `kubectl get pods -A`
shows far fewer IPs in use than 250.

Repair it (keeps live pod IPs, removes only dead allocations):

```bash
./scripts/repair-kindnet-ipam.sh
```

Run it whenever new pods stop getting IPs; it is safe at any time.

## ckad-003 (Dojo Daikokuten) container-build question

Lab `ckad-003` includes a question where the candidate builds a Docker image in
the jumphost, pushes it to a registry at `localhost:5000`, and runs it in the
cluster.

The registry chain:

1. `q1_setup.sh` starts a `ckx-registry` container on the jumphost's own docker
   daemon.
2. The jumphost publishes port 5000 to the WSL host via `docker-compose.yaml`.
3. The minikube node maps `localhost:5000` to `host.minikube.internal:5000`
   (written by a privileged job onto the node's
   `/etc/containerd/certs.d/localhost:5000/hosts.toml`).
4. So candidate pushes go to the jumphost registry, and node pulls are resolved
   through the mirror to the same registry.

The jumphost's nested dockerd uses `storage-driver: vfs` because the container
itself runs on overlayfs; nested overlay mounts fail with "invalid argument"
otherwise. cleanup-exam-env.sh removes `ckx-registry` and `/opt/course` between
exam runs.

If minikube is recreated, the node-side mirror may need re-creation; starting
lab ckad-003 re-writes it automatically via the privileged job in `q1_setup.sh`.
