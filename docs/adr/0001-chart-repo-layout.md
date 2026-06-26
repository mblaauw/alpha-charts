# ADR 0001: Chart Repository Layout

**Date:** 2026-06-26
**Status:** Accepted

## Context

We need a repository structure that supports multiple independent Helm charts, CI/CD automation, and a Helm repository for end-user consumption.

## Decision

**Monorepo with flat charts directory.** Each chart is independent (no inter-chart dependencies). The structure is:

```
charts/
├── alpha-lake/     # market-data lakehouse
├── alpha-quant/    # trading engine dashboard
└── ...             # future charts
```

## Rationale

- **Simplicity** — no subchart coordination, no dependency resolution at install time
- **Independent versioning** — each chart has its own `Chart.yaml` with independent `version` and `appVersion`
- **Clear ownership** — each chart can be released independently via CI
- **OCI distribution** — each chart pushed as a separate OCI artifact under `ghcr.io/mblaauw/charts/<name>`

## Consequences

- Users must install each chart separately
- Shared utilities (e.g., `_helpers.tpl`) must be duplicated per chart
- Release automation iterates over the `charts/` directory
