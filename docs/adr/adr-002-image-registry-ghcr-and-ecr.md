# ADR-002: Use GHCR for local clusters and ECR on EKS, with GHCR as fallback on EKS

## Context

The lab will create applications that need an image registry to publish their images and for the clusters to pull them, both in the local kind clusters and on EKS. The decision has to keep the local setup simple, without adding infrastructure whose only purpose is to serve images.

## Options considered

- **Docker Hub**: familiar and used by most tutorials, but rate limited to 100 pulls per 6 hours for anonymous users and 200 for an authenticated Personal account, with a separate identity.
- **GHCR**: free for public images, no documented pull-rate limit, classic PAT with `write:packages` for push, images are private by default until made public, and it uses the same GitHub identity already used by the repositories.
- **ECR private**: IAM authentication, same-region pulls are free, costs US$ 0.10 per GB-month, and the token expires every 12 hours outside AWS, which is friction for kind nodes.
- **ECR Public**: free up to 50 GB of storage, anonymous pulls, but adds little over GHCR.
- **Local registry**: one more component to operate, with no advantage once public registries are in use.

## Decision

- **Local (kind)**: images built for the lab's applications are published to **GHCR** and pulled by the cluster from there.
- **EKS**: use **ECR** as the primary registry.
- **EKS fallback**: use **GHCR** if ECR is unavailable.
- The registry is a **per-environment parameter** in the shared contract, never hardcoded in manifests.
- Third-party images keep coming from their upstream registries.

## Consequences

- No local registry to operate.
- Public images pull anonymously in kind, with no image pull secret.
- EKS pulls with the node IAM role, with no secret to rotate.
- The GHCR fallback is only valid for images that are published to both registries, so the publishing pipeline must push to both.
- Pushing requires a classic PAT with `write:packages`, and each new package must be made public once.
- ECR storage grows with image count, so a lifecycle policy is needed.
