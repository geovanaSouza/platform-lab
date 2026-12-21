# Architecture Decision Records

Short, one-page records of decisions made while building this lab. ADRs are written **on demand**: only when a real trade-off appears or when something forces a choice.

## Index

| ADR | Decision |
| --- | --- |
| [ADR-001](adr-001-provisioning-kind-and-terraform-eks.md) | Provision local clusters with kind and cloud clusters with Terraform on EKS |
| [ADR-002](adr-002-image-registry-ghcr-and-ecr.md) | Use GHCR for local clusters and ECR on EKS, with GHCR as fallback on EKS |
| [ADR-003](adr-003-platform-and-workload-accounts.md) | Split the lab into platform and workload accounts with central observability |
| [ADR-004](adr-004-resource-tagging-taxonomy.md) | Tag resources with five dimensions for cost and discovery |

## Writing an ADR

1. Copy [`template.md`](template.md) to `adr-NNN-<slug>.md`, using the next number.
2. Fill it in.
3. Add the row to the index above.
4. Commit with `docs(adr): adr-NNN <decision in one sentence>`.
