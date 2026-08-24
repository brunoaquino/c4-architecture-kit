# c4-architecture-kit

**If the context boundary is not in the model, it is a slide.**

C4 as code for a fictional API + MCP governance control plane. One Structurizr workspace. Three views: system context, containers, and the Catalog API components. The line between *catalog* and *runtime* is an identifier in the DSL, not a box someone drew once in a wiki.

Written by **Bruno Carvalho de Aquino**, Solutions Architect / Head of Architecture (GX2 Tecnologia · Elvoro IT Solutions).

## Problem

Teams that inventory APIs — and now MCP servers — keep drawing the catalog as if it were the gateway. The picture then hides the only decision that matters: **this system does not route traffic and does not execute tools**.

Ungoverned MCP is an uncatalogued API, one layer up. The catalog still is not the host.

## What this repository is

| Piece | Role |
|---|---|
| [`structurizr/workspace.dsl`](structurizr/workspace.dsl) | Source of truth. People, systems, containers, one component view. |
| [`c4/*.puml`](c4/) | C4-PlantUML twins that render to SVG without Structurizr Lite. |
| [`docs/diagrams/*.svg`](docs/diagrams/) | Rendered views for this README. |
| [ADR-0001](docs/adr/0001-c4-as-code.md) | Why the diagram lives in git. |
| [ADR-0002](docs/adr/0002-catalog-is-not-runtime.md) | Why Meridian is a control plane, not a gateway. |

**Meridian** is the lab system. It inventories OpenAPI documents and MCP server contracts, records ownership and lifecycle, and runs conformance. It is Apidex-shaped on purpose. It is not Apidex.

## What this repository is not

- **Not Apidex.** Apidex is the product. This kit is the public drawing of the boundary that product has to keep.
- **Not a running SaaS.** There is no catalog process to start. The artefact is the model.
- **Not a customer case study.** No invented counts of APIs, MCP servers, or "shadow traffic reduced by N%".
- **Not a deployment diagram.** Without a real environment that would be theatre.

## The boundary, in the model

```text
Governance control plane          Runtime — outside this context
+-------------------------+       +------------------------------+
| Meridian                |       | API Gateway                  |
|  catalog, ownership,    | - - > | MCP Host                     |
|  conformance            |governs| Governed HTTP APIs           |
+-------------------------+       +------------------------------+
         |                                   |
         | never invokes                     | live traffic
         | never executes tools              | host concern
```

Two relationship styles exist on purpose:

| Style | Meaning |
|---|---|
| **governs** (dashed teal) | Meridian knows the thing. It does not call it. |
| **runtime path** (dashed grey) | Live HTTP or tool execution. Meridian does not own this arrow. |

[ADR-0002](docs/adr/0002-catalog-is-not-runtime.md) is that table in prose. The Catalog API's **Boundary Guard** is that table in the component view: a gateway or MCP host can be *related as governed*, never *registered as part of Meridian*.

MCP Registry is a sibling container of Catalog API. An MCP contract is not an OpenAPI document. Folding them would hide the wedge.

## Diagrams

Sources: [C4-PlantUML](c4/) · [Structurizr DSL](structurizr/workspace.dsl)

Paste the workspace into [Structurizr DSL](https://structurizr.com/dsl) if you want the interactive views.

### 1. System context

![System context — Meridian](docs/diagrams/01-system-context.svg)

People publish and look up. Meridian talks to the IdP and to Spec Git. Everything that routes or executes sits in the runtime group.

### 2. Containers

![Containers — Meridian](docs/diagrams/02-container.svg)

Catalog API is the source of truth. Conformance is asynchronous: a publish is not a lint gate in this model. Findings are written back; they do not pretend to be a gateway policy.

### 3. Components (Catalog API)

![Components — Catalog API](docs/diagrams/03-component-catalog-api.svg)

One component view, not a tour of every container. Boundary Guard is the zoom target: that is where the context line is enforced.

## How to render

Docker is required. The images are `structurizr/structurizr` and `plantuml/plantuml`.

```bash
make check          # validate the workspace, then write SVGs
make validate       # Structurizr CLI → JSON, then scripts/check_workspace.py
make render         # C4-PlantUML → docs/diagrams/*.svg
```

CI runs the same two scripts. A pull request that drops the Boundary Guard or the three view keys fails.

## Trade-off I accepted

A single PlantUML file is easier to demo. It also lets the container view invent a system the context view never named. I accepted a duplicated PlantUML twin so the README renders on GitHub, and I kept Structurizr as the model so a rename has one place to start.

The cost: the twins can drift until export-to-PlantUML is wired. Today CI validates the DSL and compiles the `.puml` files. It does not yet prove they are equal. That gap is documented, not dressed up as "generated".

I also refused a deployment view. Boxes labelled "EKS" without an environment are decoration.

## License

[MIT](LICENSE). Copyright (c) 2026 Bruno Carvalho de Aquino.
