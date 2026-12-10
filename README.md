# o11y-platform-lab

Lab for building, instrumenting and operating an observability platform.

Everything is declarative and versioned, and kept generic enough to run both locally and in the cloud.

## Prerequisites

- [asdf](https://asdf-vm.com/guide/getting-started.html)
- [kubectl](https://kubernetes.io/docs/tasks/tools/#kubectl)
- [docker](https://docs.docker.com/engine/install/)

## Getting started

```sh
make tools
make tools-check
make hooks
```

Tools are listed in `.tool-versions`. Add one there and run `make tools` again.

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
scripts/                 # tooling scripts
docs/adr/
  README.md              # index and how to write an ADR
  template.md            # one-page ADR template
```
