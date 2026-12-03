
![Master Kubernetes the Right Way (2)](https://github.com/user-attachments/assets/16edd8d8-5f96-4422-8659-3bb490b77204)

# CK-X Simulator 🚀


A powerful Kubernetes certification practice environment that provides a realistic exam-like experience for kubernetess exam preparation.

## Major Features

- **Realistic exam environment** with web-based interface and remote desktop support
- Comprehensive practice labs for **CKAD, CKA, CKS**, and other Kubernetes certifications
- **Extended CKAD catalogue**: 8 additional exam simulators (Exams 3-10) added beyond the original set, each scored per subtask
- **Smart evaluation system** with real-time solution verification
- **Docker-based deployment** for easy setup and consistent environment
- **Timed exam mode** with real exam-like conditions and countdown timer 


## 

Watch live demo video showcasing the CK-X Simulator in action:

[![CK-X Simulator Demo](https://img.youtube.com/vi/EQVGhF8x7R4/0.jpg)](https://www.youtube.com/watch?v=EQVGhF8x7R4)

## Installation

#### Linux & macOS
```bash
curl -fsSL https://raw.githubusercontent.com/sailor-sh/CK-X/master/scripts/install.sh | bash
```

#### Windows ( make sure WSL2 is enabled in the docker desktop )
```powershell
irm  https://raw.githubusercontent.com/sailor-sh/CK-X/master/scripts/install.ps1 | iex
```

### Manual Installation
For detailed installation instructions, please refer to our [Deployment Guide](scripts/COMPOSE-DEPLOY.md).

### Running against your own minikube

This checkout is configured to use an existing minikube cluster instead of the bundled k3d cluster.
See [Running CK-X against an existing minikube cluster](docs/minikube-backend.md).

## Instructions for Agents

Quick operating manual for AI coding agents working in this repo.
The whole product is a Docker Compose stack; treat every change as "edit file, rebuild one service, verify".

- Launch everything: `docker compose up -d --build` from the repo root.
- The user entry point is `nginx` on port `30080`; the UI is served by `webapp`, the backend API by `facilitator` under `/facilitator/api/v1/`.
- Exam content lives in `facilitator/assets/exams/<cert>/<id>/`: `assessment.json`, `config.json`, and either
  - declarative assets: `manifests/` (YAML applied by the bootstrap), `taskfiles/` (copied to `/course/`), `hooks/{pre,post}/` (the few steps that need code), optional `verify_setup.sh` asserting the promised initial state, or
  - the legacy `scripts/setup/q*_setup.sh` scripts (run with `set -e`; exams that still use them).
- Anything under `facilitator/` is baked into the image: after editing it run `docker compose up -d --build facilitator`.
- Same rule for the desktop: after editing `remote-desktop/` run `docker compose up -d --build remote-desktop`.
- This checkout needs a Kubernetes backend reachable from the jumphost container.
- It is wired for a host minikube cluster: a generated kubeconfig is mounted into the jumphost at `/home/candidate/.kube/kubeconfig` and the jumphost joins the cluster's Docker network (see `docs/minikube-backend.md`).
- Other local backends work the same way (kind, k3d, ...): point that kubeconfig mount at your cluster and make sure the jumphost can reach the API server, e.g. by joining the right Docker network.
- Starting an exam makes the `jumphost` run every `scripts/setup/q*_setup.sh` against the cluster.
- Scoring runs the matching `scripts/validation/*.sh` on the jumphost at evaluation time; exit code 0 means the subtask passed.
- Exam state and results live in `redis` under keys like `exam:result:<examId>` and survive container restarts.
- Containers are `node:18-alpine`: no `python3`, limited tooling - prefer `kubectl`, `jq`, or `node -e` via `docker exec`.
- Verify with `docker compose ps`, `docker compose logs <service>`, and by running one exam end to end before declaring success.

## Community & Support

- Join our [Discord Community](https://discord.gg/6FPQMXNgG9) for discussions and support
- Feature requests and pull requests are welcome

## Adding New Labs

Check our [Lab Creation Guide](docs/how-to-add-new-labs.md) for instructions on adding new labs.

## Contributing

We welcome contributions! Whether you want to:
- Add new practice labs
- Improve existing features
- Fix bugs
- Enhance documentation


## Disclaimer

CK-X is an independent tool, not affiliated with CNCF, Linux Foundation, or PSI. We do not guarantee exam success. Please read our [Privacy Policy](docs/PRIVACY_POLICY.md) and [Terms of Service](docs/TERMS_OF_SERVICE.md) for more details about data collection, usage, and limitations.

## Acknowledgments

- [DIND](https://www.docker.com/)
- [K3D](https://k3d.io/stable/)
- [Node](https://nodejs.org/en)
- [Nginx](https://nginx.org/)
- [ConSol-Vnc](https://github.com/ConSol/docker-headless-vnc-container/)

## License

This project is licensed under the Business Source License 1.1 (BSL 1.1). Personal, educational, research, and non-production use is allowed, but commercial/production usage and SaaS monetization require a separate commercial license from Sailor.sh. See the `LICENSE` file for full terms.
