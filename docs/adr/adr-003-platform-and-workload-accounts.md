# ADR-003: Split the lab into platform and workload accounts with central observability

## Context

The lab needs three things in the same Kubernetes ecosystem: the shared delivery control plane (ArgoCD), the observability backend, and the application workloads that generate telemetry. Putting everything in one account and one cluster is the shortest path, but it mixes shared delivery with workloads, hides account-level isolation, and pushes toward a full observability stack per cluster. The lab also has to keep a local and a cloud shape, so the split must be expressible in both.

## Options considered

- **One account, one cluster**: simplest to bootstrap and cheapest, but no account boundary, one blast radius, shared quotas, and no place to learn cross-account access.
- **One account, multiple clusters**: separates platform from workloads by cluster and keeps IAM simple, but still shares account quotas and cannot model a real multi-account organization.
- **Two accounts, observability per cluster**: isolates platform from workloads, but duplicates the backend, splits retention, and makes a global query impossible.
- **Two accounts, central observability**: isolates platform from workloads, keeps one query and retention surface, at the cost of a shared central dependency and cross-account access.
- **Three accounts, with observability on its own**: stronger isolation, but more wiring, more budgets, and more operational overhead than a lab needs.

## Decision

- The lab uses **two accounts**: `platform` and `workloads`.
- The `platform` account runs the shared **delivery control plane** (ArgoCD) and the **central observability backend** (metrics, logs and traces storage, plus Grafana).
- The `workloads` account runs the **application workloads** and the **per-cluster collection agents**.
- Observability is **central**: agents stay close to the workloads, while storage, retention and query live in the platform account.
- Local kind mirrors the **cluster topology** with a platform cluster and workload clusters. The account boundary exists only in the cloud.

## Consequences

- Access from the platform ArgoCD to workload clusters must be designed as a separate decision, without static credentials.
- The central cluster becomes a shared dependency and a single point of failure for both delivery and visibility. That trade-off is accepted to avoid two central clusters.
- Platform and workloads no longer share account-level quotas or IAM, which improves blast radius and cost attribution.
- A full observability stack per workload cluster is avoided, so retention and global query stay in one place.
- Local parity covers cluster roles, not account isolation; cross-account behavior is only exercised on cloud.
