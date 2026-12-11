# gitops-apps

**What runs, per product, per environment.** Product teams change this repository; the hub ArgoCD of each environment reads it and keeps its product clusters in step.

> Original and generic; example names only. The control plane that reads this repository is [`argocd-platform`](https://github.com/guhasourav1990-art/argocd-platform).

## The contract with the hub

The hub generates **one Application per folder** shaped like this:

```
products/<product>/<service>/overlays/<env>
```

```mermaid
flowchart LR
    subgraph REPO["This repository"]
      B["products/orders/api/base<br/>what is common"]
      D["overlays/dev"] --> B
      S["overlays/stage"] --> B
      P["overlays/prod"] --> B
    end
    D -- "read by the dev hub" --> CD["orders-dev cluster"]
    S -- "read by the stage hub" --> CS["orders-stage cluster"]
    P -- "read by the prod hub" --> CP["orders-prod cluster"]
```

Because the hub matches a cluster's `product` and `env` labels to the folder path, a product's clusters only ever receive that product's folders, and a cluster only receives its own environment's overlay.

## Layout

```
products/
  <product>/
    <service>/
      base/             deployment, service: what is common to every environment
      overlays/
        dev/            replica count, image digest (the hub creates the namespace)
        stage/
        prod/
        local/          optional: for the throwaway local demo; the hub ignores it
docs/adr/               decisions
scripts/check.sh        renders every overlay, checks digest pinning, scans manifests
scripts/local-demo.sh   optional: run the local overlay on a kind cluster (needs Docker)
```

## How an image gets here

Applications never write a tag by hand. The shared pipeline ([`platform-workflows`](https://github.com/guhasourav1990-art/platform-workflows)) opens a pull request that sets **the image digest** in one overlay:

```yaml
images:
  - name: orders/api                       # the logical name used in the base manifest
    newName: 111111111111.dkr.ecr.us-east-1.amazonaws.com/orders/api
    digest: sha256:...                     # the promoted image, never a movable tag
```

- Dev and stage pull requests merge themselves once checks pass; the hub syncs them automatically.
- Prod pull requests wait for a human; the prod hub then syncs **manually** under a change request.
- Rollback is a revert of that commit.

## Add a service (four steps)

1. Copy `products/orders/api` to `products/<product>/<service>`.
2. Edit the base: image logical name, ports, probes, resources.
3. Adjust each overlay's replica count. Leave the `digest` line to the pipeline. Don't add a `Namespace`: the hub creates it with the restricted pod-security label, and `scripts/check.sh` fails if an overlay ships one.
4. Open a pull request. CI renders and scans every overlay; a reviewer approves. Once the platform has registered your product's clusters, the hub creates the Applications by itself.

You never write an ArgoCD Application.

## The baseline every service inherits

Non-root user, read-only root filesystem, dropped capabilities, no service-account token, resource requests, memory limit, health probes, and a namespace (created by the hub) that enforces the restricted pod security standard. The scan in `scripts/check.sh` keeps it that way.

## Verified status

| Claim | Evidence | State |
|---|---|---|
| Every dev, stage and prod overlay renders and every image is pinned by digest | `scripts/check.sh` | ✅ run locally |
| Rendered manifests pass the security scan (264 checks passed, 3 documented skips) | checkov | ✅ run locally |
| The hub generates Applications from this layout | none | 🎯 needs a live hub; rendered only |
| Overlays run on a real cluster | `scripts/local-demo.sh up` | 🎯 needs Docker; not yet run |
| CI green on GitHub | [ci workflow](https://github.com/guhasourav1990-art/gitops-apps/actions/workflows/ci.yml) | ✅ ran in CI, green on main |

## Known gaps (on purpose, visible)

- The digest in each overlay is a placeholder of zeros until the first real build.
- One sample service. A real estate has many products; the layout scales by folder.
- No progressive delivery manifests yet (the add-on exists in `argocd-platform`).

## License

MIT
