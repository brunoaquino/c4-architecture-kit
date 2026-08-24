---
status: accepted
date: 2026-08-24
decision-makers:
  - Bruno Carvalho de Aquino
---

# ADR-0001: Record C4 as code, not as a slide

## Context

Architecture reviews fail in the same way every time: someone pastes a PNG from a whiteboard tool into Confluence. A week later the boxes have moved in production and the picture has not. The argument then becomes "the diagram is stale" instead of "the boundary is wrong".

This repository exists to show one system — a fictional API + MCP governance control plane — at three C4 levels. The audience is a Head of Platform who will spend three minutes here. A screenshot without a source file does not survive a pull request.

```text
where does the diagram live?
    /                    \
PNG in a wiki            model in git
    |                         |
refused                    accepted
no diff                    Structurizr DSL
two truths                 one model, three views
boundary is decoration     boundary is an identifier
```

## Options

1. **draw.io / Lucid / PowerPoint** — fast for a workshop. The file is binary or XML that no reviewer reads. Context, container, and component drift independently because they are three canvases.
2. **C4-PlantUML only** — text, reviewable, renders anywhere PlantUML runs. Each diagram is a separate file. Relationships get copied. A rename in the context view does not fail the container view.
3. **Structurizr DSL as the model, C4-PlantUML as a readable twin** — one workspace defines people, systems, containers, components, and relationships. Views are queries over that model. PlantUML copies exist so GitHub and a Makefile can render SVG without Structurizr Lite.

## Decision

Use **Structurizr DSL** (`structurizr/workspace.dsl`) as the source of truth. Keep three C4-PlantUML files that tell the same story so the README can render without a Structurizr account.

A new box starts in the DSL. If it cannot be named there, it is not in the architecture.

## Consequences

- A pull request can show that a system moved from "Meridian" to "Runtime — outside this context".
- Three views cannot invent three different catalogs. The cost is discipline: PlantUML is hand-maintained today. Generating it from the CLI is the next step, not a claim I will make before the script exists.
- Workshop sketches still happen. They do not ship. If the sketch disagrees with the model, the model wins or the model changes.
