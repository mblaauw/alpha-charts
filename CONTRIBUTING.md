# Contributing

## Prerequisites

- [Helm](https://helm.sh) v3.16+
- [chart-testing](https://github.com/helm/chart-testing) (`ct`)
- [helm-unittest](https://github.com/helm-unittest/helm-unittest)
- [pre-commit](https://pre-commit.com)
- [Trivy](https://trivy.dev)
- [kubeconform](https://github.com/yannh/kubeconform)
- [pluto](https://pluto.docs.fairwinds.com)

## Workflow

We follow a **trunk-based development** workflow with semantic commits:

```
┌────────────────────────────────────────────────────────────┐
│                         main                                │
│  ┌────────────┐    ┌────────────┐    ┌────────────┐       │
│  │ feat/chart │ →  │  validate  │ →  │   merge    │       │
│  │   xyz      │    │  (CI)      │    │            │       │
│  └────────────┘    └────────────┘    └────────────┘       │
└────────────────────────────────────────────────────────────┘
                          │
                    ┌─────▼──────┐
                    │  Release   │ ← GitHub Actions on main
                    │  (OCI + GH │
                    │   Pages)   │
                    └────────────┘
```

### Commit messages

Use [Conventional Commits](https://www.conventionalcommits.org):

```
<type>(<scope>): <description>

types: feat, fix, chore, docs, ci, refactor, test
scopes: alpha-lake, alpha-quant, release, ci, deps
```

Examples:
```
feat(alpha-lake): add network policy support
fix(alpha-quant): correct ingress path matching
ci: add security scan workflow
docs(alpha-lake): document API key configuration
```

## Chart development

```bash
# Install pre-commit hooks
pre-commit install

# Validate all charts
make validate

# Run unit tests
make test

# Run security scan
make trivy

# Package for release
make package
```

## Versioning

Chart versions follow [SemVer 2.0](https://semver.org). The `version` field in `Chart.yaml` is the chart version, while `appVersion` tracks the application version.

| Bump | When |
|------|------|
| Major | Incompatible chart changes |
| Minor | New feature or configuration option |
| Patch | Bug fix or non-functional change |

## PR checklist

- [ ] `make validate` passes
- [ ] `make test` passes (helm-unittest)
- [ ] `make trivy` passes (no HIGH/CRITICAL)
- [ ] Chart version bumped if needed
- [ ] README updated for new configuration options
- [ ] Conventional commit message used
