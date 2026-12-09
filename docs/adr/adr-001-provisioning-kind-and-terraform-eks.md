# ADR-001: Provision local clusters with kind and cloud clusters with Terraform on EKS

## Context

The lab needs a local Kubernetes cluster that behaves like a managed cloud cluster, supports multi-cluster scenarios (per-cluster dedupe, global query), and does not require an additional Linux VM to manage. The same provisioning layer also has to cover EKS later. The original plan assumed Terraform for both environments, which raised the question of whether Terraform should wrap local clusters too.

## Options considered

- **kind**: Kubernetes in Docker, closest to upstream, multi-node and multi-cluster through versioned YAML. No built-in LoadBalancer or registry, nodes are containers so node-level metrics are sandboxed.
- **minikube**: easier addons and drivers, profiles for multi-cluster. An optional VM driver improves node realism but adds a VM to manage, and configuration is less declarative than a kind config file.
- **k3d**: k3s in Docker. Convenient (built-in registry, servicelb), but it is a distribution with competing defaults (Traefik, klipper-lb), different paths and datastore, and its own version cadence.
- **k3s native**: realistic node behavior; on a non-Linux host it requires a Linux VM, adding hardware and network complexity, while on a Linux host it runs natively.
- **Terraform wrapping local clusters** (community provider or `local-exec`): adds state and HCL without real standardization, and community providers tend to lag Kubernetes releases.

## Decision

- Local clusters are provisioned with **kind**, using one versioned YAML config per cluster.
- Cloud clusters are provisioned with **Terraform targeting EKS** (AWS provider plus the EKS module).
- Terraform is **not** used to provision local clusters.
- Portability between local and cloud comes from a **shared contract** (cluster naming, kubeconfig context, namespaces, storage and ingress classes, image registry per environment), not from identical provisioning code.
- LoadBalancer, gateway and image registry are separate decisions, recorded in their own ADRs.

## Consequences

- kind keeps the local path closest to upstream and cheap to reproduce.
- Node-level metrics (node-exporter, hostmetrics) are distorted locally and will be validated on EKS, where nodes are real.
- Two provisioning paths must be maintained, unified by the contract rather than by tooling.
- The VM trade-off is host-dependent, but upstream fidelity remains the primary criterion, so k3s stays out of scope even on a Linux host.
