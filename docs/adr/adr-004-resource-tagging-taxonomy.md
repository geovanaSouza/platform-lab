# ADR-004: Tag resources with five dimensions for cost and discovery

## Context

The lab needs one tag vocabulary across accounts and Terraform stacks. The same tags have to explain where cost comes from, support budgets by tag combination, and make existing resources findable by project, environment and component.

This is a study lab run by one person. There are no real teams, internal chargeback or separate payers. `Project`, `Environment` and `Component` describe resources that exist in the lab. `BudgetOwner` and `ManagedBy` are simulated roles used to exercise the responsibility model a real deployment would need; their values are labels, not an org chart.

## Options considered

- **Tags only for cost**: a minimal set of billing keys. It covers budgets, but does not help locate resources by functionality and mixes identity with responsibility.
- **Free-form tags per stack**: flexible in the short term, but values drift, filters break and budgets miss resources.
- **Fixed five-key taxonomy**: one vocabulary for cost, discovery and simulated ownership, at the cost of defining and applying five keys consistently.

## Decision

Use five keys, split into two groups: identity (what it is and where it runs) and responsibility (who pays and who operates).

| Key | Dimension | Meaning | Examples |
| --- | --- | --- | --- |
| `Project` | product or larger system the resource belongs to | not the environment, the team or the service | `platform`, `commerce` |
| `Environment` | deployment environment | its value is not repeated in another tag as a prefix or suffix | `lab`, `prod` |
| `Component` | part of the product that generates the cost or provides the functionality | always a real name, even for support resources | `terraform-state`, `eks`, `argocd`, `orders-api`, `checkout-api` |
| `BudgetOwner` | who pays, owner of the budget | simulated role in this lab | `platform`, `orders-team`, `checkout-team`, `shared` |
| `ManagedBy` | who operates and is contacted | simulated role in this lab, never `shared` | `platform`, `orders-team`, `checkout-team` |

Rules:

- Values are lowercase kebab-case. Tags are case-sensitive. Use the same literal in every stack and filter.
- `Project` is the larger product or system, not the environment or team. `platform` is for platform resources; `commerce` is an example of a product that contains components such as orders-api and checkout-api.
- `Environment` carries the environment dimension. Its value is not repeated in another tag as a prefix or suffix.
- `Component` is always a real name, including support resources such as `terraform-state`. Never use `shared` as a `Component`. Do not repeat the `Project` in the component name: use `Project=platform` with `Component=eks`, not `platform-eks`.
- `BudgetOwner` is who pays. It accepts a role or `shared`. Use `shared` only for a pooled cost whose allocation happens outside AWS. `shared` is an explicit decision, not a gap: if the payer is unknown, the tag is missing and the cost appears as untagged.
- `BudgetOwner=shared` still requires a concrete `ManagedBy`. Shared cost does not mean shared ownership.
- `ManagedBy` is who operates and should be contacted. Never `shared`. It can differ from `BudgetOwner`: a cluster shared between areas has `BudgetOwner=shared` and `ManagedBy=platform`.
- Dimensions do not repeat each other: `Project` says which product the resource serves, `Component` says what spends, `BudgetOwner` says who pays and `ManagedBy` says who operates.

In this lab, `BudgetOwner` and `ManagedBy` are simulation labels. If the lab becomes a real workload, the values are reviewed to reflect real ownership while the keys stay the same.

### How cost and discovery use the tags

Cost attribution is high-level and depends on billing activation. Cost Explorer and Budgets only see a tag after it is activated as a cost allocation tag in the payer account. Activation is free and has a limit of 50 active keys per payer account.

Resource discovery uses the tags attached to the resource. Tag-based queries do not need cost allocation activation, but they only find resources that actually carry the tag. Missing tags are a coverage gap to fix, never a reason to use `shared`.

### Terraform pattern

Each stack applies the five tags through the provider `default_tags` and overrides them at the resource level when the component, payer or operator is narrower:

```hcl
provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = var.project
      Environment = var.environment
      Component   = var.component
      BudgetOwner = var.budget_owner
      ManagedBy   = var.managed_by
    }
  }
}

resource "aws_ecr_repository" "orders_api" {
  # ...
  tags = {
    Component   = "orders-api"
    BudgetOwner = "orders-team"
    ManagedBy   = "orders-team"
  }
}
```

A tag declared on the resource overrides the `default_tags` value for that key. `default_tags` only covers taggable resources managed by Terraform. Resources created dynamically by controllers, such as EBS volumes from persistent volume claims, load balancers, ENIs and node group instances, need explicit tag propagation. Automatic inheritance cannot be assumed.

### Limit: cost inside the cluster

AWS tags do not reach pods or namespaces. In a multi-tenant cluster, the cluster cost stays on `Component=eks` with `BudgetOwner` set to the payer and `ManagedBy` set to the operator. The tags cannot say how much belongs to orders and how much belongs to checkout. For that:

- use namespaces and `app.kubernetes.io/*` labels per area and service;
- use OpenCost or Kubecost reading those labels to allocate compute;
- or use node groups per area or service with their own `BudgetOwner` tag if AWS-level allocation needs to follow the split.

These are different layers: AWS tags provide high-level allocation by environment, component, payer and operator; fine-grained compute allocation belongs to a cluster tool.

## Consequences

- Cost views, budgets and resource discovery share one vocabulary, so a tag combination such as `Project=commerce` and `Component=orders-api` means the same thing everywhere.
- Budgets depend on tag activation, propagation and complete tagging coverage. Gaps show as untagged cost and are fixed by tagging, not by assigning `shared`.
- Dynamic resources need explicit propagation and are not covered by `default_tags` alone.
- The simulated responsibility roles keep the lab honest about what exists and what is being practiced; they are revisited if the lab becomes real.
- Pod-level and namespace-level chargeback stays with Kubernetes labels and a cluster cost tool, outside the scope of AWS tags.
