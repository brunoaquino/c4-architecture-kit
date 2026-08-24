#!/usr/bin/env python3
"""Assert the exported Structurizr workspace still holds the three C4 views and the context boundary."""

from __future__ import annotations

import json
import sys
from pathlib import Path
from typing import Any


REQUIRED_NAMES = {
    "Meridian",
    "Catalog API",
    "MCP Registry",
    "Boundary Guard",
    "API Gateway",
    "MCP Host",
    "Governed HTTP APIs",
}

REQUIRED_VIEWS = {
    "system-context",
    "containers",
    "catalog-api-components",
}


def collect_names(node: Any, acc: set[str]) -> None:
    if isinstance(node, dict):
        name = node.get("name")
        if isinstance(name, str) and name:
            acc.add(name)
        for value in node.values():
            collect_names(value, acc)
        return
    if isinstance(node, list):
        for item in node:
            collect_names(item, acc)


def collect_view_keys(views: dict[str, Any]) -> set[str]:
    keys: set[str] = set()
    for collection_name in ("systemContextViews", "containerViews", "componentViews"):
        collection = views.get(collection_name) or []
        if not isinstance(collection, list):
            continue
        for view in collection:
            if isinstance(view, dict) and isinstance(view.get("key"), str):
                keys.add(view["key"])
    return keys


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print("usage: check_workspace.py <workspace.json>", file=sys.stderr)
        return 2

    path = Path(argv[1])
    workspace = json.loads(path.read_text())
    names: set[str] = set()
    collect_names(workspace.get("model"), names)

    missing_names = sorted(REQUIRED_NAMES - names)
    if missing_names:
        print("Model is missing required names:", ", ".join(missing_names), file=sys.stderr)
        return 1

    view_keys = collect_view_keys(workspace.get("views") or {})
    missing_views = sorted(REQUIRED_VIEWS - view_keys)
    if missing_views:
        print("Views missing keys:", ", ".join(missing_views), file=sys.stderr)
        found = ", ".join(sorted(view_keys)) or "(none)"
        print("Found:", found, file=sys.stderr)
        return 1

    print("Structurizr model and views look consistent.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
