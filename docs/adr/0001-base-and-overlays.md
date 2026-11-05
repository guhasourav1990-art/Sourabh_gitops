# ADR 0001: One base, one overlay per environment, ArgoCD Applications beside them

- **Status:** Accepted
- **Deciders:** Platform owner
- **Last reviewed:** 2026-11-05

## Context
Dev, stage and prod must run the same application definition so that promotion has no surprises, yet differ in size and in how changes are allowed in.

## Considered options
1. **A copy of the manifests per environment.** Simple, but the copies drift.
2. **Helm values per environment.** Flexible, but templates are harder to review and scan.
3. **Kustomize base plus overlays (chosen).** The base is the single definition; each overlay states only what differs.

## Outcome
`base/` holds the hardened application. `overlays/<env>/` sets the namespace and replica count. `apps/` holds the ArgoCD Applications: dev and stage sync automatically, **prod is synced manually under a change request**. CI renders every overlay and scans the result.

## Consequences
- A change to the base reaches every environment through the normal promotion order.
- Promotion by image digest instead of tag is a target, not yet in place.
- The delivery repo is separate from the Terraform repos, so application releases never need infrastructure access.
