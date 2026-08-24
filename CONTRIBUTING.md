# Contributing

This repository is a C4-as-code kit, not a product. Changes should make the **context boundary** clearer, not add boxes for decoration.

## Rules

1. Start in `structurizr/workspace.dsl`. If an element cannot be named there, it is not in the architecture.
2. Keep the three C4-PlantUML files aligned with the same people, systems, and relationships.
3. Do not invent customer counts, API totals, or "governance coverage" percentages.
4. Runtime (API Gateway, MCP host, governed APIs) stays **outside** Meridian unless you supersede [ADR-0002](docs/adr/0002-catalog-is-not-runtime.md).
5. Render before you open a pull request:

```bash
bash scripts/validate.sh
bash scripts/render.sh
```

Docker is required (`structurizr/structurizr`, `plantuml/plantuml`). PlantUML writes SVG to `docs/diagrams/`. Structurizr writes JSON to `structurizr/out/` (gitignored).
