# Sourabh_gitops

The delivery side of the platform: what runs in each environment, declared in Git and applied by ArgoCD.

Companion to [Sourabh_tf](../Sourabh_tf) (module library), [infra-live](../infra-live) (product infrastructure) and [platform-architecture](../platform-architecture) (the why). Original and generalized; example names only.

## What is here

```
base/       the hardened sample application (single definition)
overlays/   dev, stage, prod: namespace and replica count only
apps/       ArgoCD Applications (dev and stage automatic, prod manual)
scripts/    check.sh (render + scan), local-demo.sh (throwaway local cluster)
docs/adr/   decisions
```

## Verified status

| Claim | Evidence | State |
|---|---|---|
| Overlays build and pass the security scan | `scripts/check.sh` | ✅ run locally |
| Overlays run on a real cluster | `scripts/local-demo.sh up` | 🎯 needs Docker; not yet run |
| ArgoCD syncs from a real repository | none | 🎯 `REPO_URL` is a placeholder until the repo is pushed |
| CI workflow green on GitHub | none | 🎯 not yet pushed |

## Run it yourself

```
scripts/check.sh            # render all overlays and scan them
scripts/local-demo.sh up    # optional: dev overlay on a local kind cluster (needs Docker)
scripts/local-demo.sh down
```

## Promotion model

CI commits the new image tag into the dev overlay; promotion copies the tag to the next overlay. dev and stage sync automatically; **prod syncs manually**. Promotion by image digest is a target.

## How a product team uses this repo

1. Copy `base/sample-app` to `base/<your-app>` and change the image and ports.
2. Add one overlay per environment under `overlays/`.
3. Add three ArgoCD Applications under `apps/`.
4. Open a pull request. CI renders and scans everything before a human reviews it.

Infrastructure the app needs (database, queue, bucket) is declared in [infra-live](../infra-live), not here.
