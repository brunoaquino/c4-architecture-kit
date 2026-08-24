---
status: accepted
date: 2026-08-24
decision-makers:
  - Bruno Carvalho de Aquino
---

# ADR-0002: The catalog is not the runtime

## Context

API and MCP governance products collapse when the control plane starts to look like a gateway. Teams ask the catalog to "just proxy this call" or to "just execute that tool". The box then owns inventory *and* traffic. Blast radius, authn, and on-call all change. The C4 context diagram becomes a lie: everything is inside one system because it was convenient.

Meridian is a fictional lab system for that problem. It inventories OpenAPI documents and MCP servers. It records ownership and lifecycle. It runs conformance. It does not sit on the HTTP request path. It does not execute MCP tools.

The product-shaped version of this problem is Apidex. This repository does not implement Apidex. It draws the boundary a product like that must keep.

```text
what is Meridian?
    /                         \
catalog + conformance          gateway + agent runtime
    |                               |
accepted                         refused
inventory, owner, lint           routes, executes
dashed "governs"                 live traffic
Boundary Guard rejects           one box, two jobs
```

## Options

1. **Catalog plus gateway in one system** — one deploy, one diagram, one team. The catalog outage becomes a traffic outage. MCP execution inherits the catalog's credentials. Reviewers cannot see the boundary because there is none.
2. **Catalog that "only" calls the APIs it inventories** — looks harmless. It is a hidden HTTP client with a confused-deputy problem. The same shape as an MCP tool that accepts a URL.
3. **Catalog as a control plane, runtime as neighbours** — Meridian relates to the API Gateway, the MCP host, and the governed APIs with a *governs* relationship. Those systems stay outside the Meridian software system. The Catalog API's Boundary Guard refuses to persist a runtime as a Meridian container.

## Decision

**Meridian is a control plane.** API Gateway, MCP host, and governed HTTP APIs are software systems outside its context. The relationship is catalog, not call.

The Boundary Guard component is that sentence in code: a gateway or host can be *related as governed*, never *registered as part of Meridian*.

MCP Registry is a sibling container of Catalog API, not a route inside it. An MCP contract is not an OpenAPI document. Folding them hides the wedge.

## Consequences

- Context, container, and component views all show the same line. If a future change puts a proxy in Catalog API, the model must move that box into the runtime group or the ADR must be superseded.
- Operators cannot use Meridian to "try the API". That is intentional. Execution needs identity that this system does not hold.
- Two write paths (OpenAPI vs MCP) share one ownership model. That is the cost of not pretending they are the same artefact.
- No customer counts, no "N APIs under management". This is a lab model. Metrics stay out until there is a number I will put my name on.
