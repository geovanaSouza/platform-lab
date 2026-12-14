# platform-lab

Hands-on lab for building and operating a shared platform layer: Kubernetes clusters, GitOps with ArgoCD, and observability. Everything is declarative and versioned, and the same configuration runs locally on kind and on EKS.

The current focus is observability: collecting, storing and querying metrics, logs and traces from workloads running on the platform.

## Prerequisites

- [asdf](https://asdf-vm.com/guide/getting-started.html)
- [kubectl](https://kubernetes.io/docs/tasks/tools/#kubectl)
- [docker](https://docs.docker.com/engine/install/)
- [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)

## Getting started

```sh
make tools
make tools-check
make hooks
```

Tools are listed in `.tool-versions` and installed via asdf. Add one there and run `make tools` again.

`make hooks` installs the git pre-commit hook, which runs `gitleaks` before every commit. `make hooks-run` scans all tracked files on demand.

## Security

Never commit credentials, access keys, tokens or passwords, nor `terraform.tfstate`, `*.tfplan`, real `*.tfvars`, `kubeconfig`, `.env` or private keys.

The pre-commit hook blocks commits that contain secrets, and `.gitignore` covers local artifacts.

## Local cluster

```sh
make kind-up
kubectx kind-platform
```

`make kind-down` deletes the cluster. Cluster configs live in `clusters/kind/`.

## Structure

```text
.tool-versions           # pinned tool versions, installed via asdf
.pre-commit-config.yaml  # git hooks
Makefile                 # entry points for tools, hooks and the local cluster
clusters/kind/           # local cluster configs
scripts/                 # tooling scripts (tools.sh)
docs/adr/
  README.md              # index and how to write an ADR
  template.md            # one-page ADR template
```
