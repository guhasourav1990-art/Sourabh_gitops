# ADR-0002: One folder per product, service and environment, read by the hub

- **Status:** Accepted
- **Deciders:** platform owner
- **Last reviewed:** 2026-11-10

## Context
The hub generates Applications from this repository. The folder layout is therefore an interface: it decides who can deploy what, where.

## Options
1. **Hand-written Application files** next to the manifests. Familiar, but every new service means a new file and a chance to point at the wrong cluster.
2. **A flat list of services** with the environment in the file name. Short, but nothing ties a service to a product.
3. **`products/<product>/<service>/overlays/<env>` (chosen).** The path carries the product, the service and the environment.

## Decision
Option 3. The hub matches a cluster's `product` and `env` labels to the path, so a product's clusters only receive that product's folders for that environment. Applications are generated; nobody writes them.

## Consequences
- ✅ Adding a service is adding a folder. Adding an environment is adding an overlay.
- ✅ A team cannot deploy into another product's clusters: the path will not match.
- ✅ Image changes are a one-line, reviewable diff in one overlay.
- ⚠️ The layout is a contract: renaming a folder renames the Application and can redeploy it. Treat moves as migrations.
- ⚠️ One namespace per product (the product name) on a cluster per environment; products that need several namespaces need a documented exception.
- 🔁 Revisit if a product needs to span several clusters in one environment with different configuration.
