# o11y-platform-lab

Lab for building, instrumenting and operating an observability platform.

Everything is declarative and versioned, and kept generic enough to run both locally and in the cloud.

## Prerequisites

- [asdf](https://asdf-vm.com/guide/getting-started.html)

## Getting started

```sh
make tools
make tools-check
```

Tools are listed in `.tool-versions`. Add one there and run `make tools` again.

## Local cluster

```sh
make kind-up
kubectx kind-prod-a
```

`make kind-down` deletes the cluster. Cluster configs live in `clusters/kind/`.

## Structure

```text
clusters/kind/   # local cluster configs
scripts/         # tooling scripts
docs/adr/
  README.md      # index and how to write an ADR
  template.md    # one-page ADR template
```
