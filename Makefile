SHELL := /bin/bash
.SHELLFLAGS = -eo pipefail -c
.ONESHELL:

CHART_DIRS := charts/alpha-lake charts/alpha-quant
CHARTS := $(wildcard charts/*/Chart.yaml)
CHART_NAMES := $(foreach f,$(CHARTS),$(shell grep '^name:' $(f) | awk '{print $$2}'))

# ── Quality ──────────────────────────────────────────────────────────

.PHONY: lint
lint: ## Lint all charts
	@for dir in $(CHART_DIRS); do
		echo "==> Linting $$dir"
		helm lint $$dir
	done

.PHONY: template
template: ## Render all chart templates
	@for dir in $(CHART_DIRS); do
		echo "==> Templating $$dir"
		helm template $$(basename $$dir) $$dir
	done

.PHONY: template-all
template-all: template ## Template all charts in all supported configurations
	@echo "==> alpha-lake (external mode)"
	helm template alpha-lake charts/alpha-lake --set postgres.enabled=false --set rustfs.enabled=false \
		--set external.postgres.host=pg.example.com --set external.s3.endpoint=s3.example.com:9000 2>&1 > /dev/null
	@echo "==> alpha-quant (no persistence)"
	helm template alpha-quant charts/alpha-quant --set persistence.enabled=false 2>&1 > /dev/null

.PHONY: validate
validate: lint template-all ## Run all validation (lint + render)

# ── Unit Tests (helm-unittest) ──────────────────────────────────────

.PHONY: test
test: ## Run helm-unittest for all charts
	@for dir in $(CHART_DIRS); do
		echo "==> Testing $$dir"
		helm unittest --helm3 -f 'tests/**/*.yaml' $$dir
	done

.PHONY: test-update
test-update: ## Update helm-unittest snapshots
	@for dir in $(CHART_DIRS); do
		helm unittest --helm3 -u -f 'tests/**/*.yaml' $$dir
	done

# ── Package & Release ───────────────────────────────────────────────

.PHONY: package
package: ## Package charts into docs/ directory
	@mkdir -p docs
	@for dir in $(CHART_DIRS); do
		helm package $$dir -d docs/
	done

.PHONY: repo-index
repo-index: package ## Generate Helm repo index
	helm repo index docs/ --url https://mblaauw.github.io/alpha-charts

.PHONY: oci-push
oci-push: ## Push charts to GHCR OCI registry
	@for dir in $(CHART_DIRS); do
		name=$$(grep '^name:' $$dir/Chart.yaml | awk '{print $$2}')
		version=$$(grep '^version:' $$dir/Chart.yaml | awk '{print $$2}')
		helm package $$dir -d /tmp/helm-charts/
		helm push /tmp/helm-charts/$$name-$$version.tgz oci://ghcr.io/mblaauw/charts
	done

# ── Security & Conformance ──────────────────────────────────────────

.PHONY: kubeconform
kubeconform: ## Validate rendered manifests against K8s schemas
	@helm template alpha-lake charts/alpha-lake | kubeconform --strict -summary
	@helm template alpha-quant charts/alpha-quant | kubeconform --strict -summary

.PHONY: pluto
pluto: ## Check for deprecated K8s API versions
	@helm template alpha-lake charts/alpha-lake > /tmp/alpha-lake.yaml
	@helm template alpha-quant charts/alpha-quant > /tmp/alpha-quant.yaml
	@pluto detect-files -d /tmp/alpha-lake.yaml -o wide || true
	@pluto detect-files -d /tmp/alpha-quant.yaml -o wide || true

.PHONY: trivy
trivy: ## Scan charts with Trivy
	@for dir in $(CHART_DIRS); do
		trivy config --severity HIGH,CRITICAL $$dir
	done

# ── Dependencies ────────────────────────────────────────────────────

.PHONY: deps
deps: ## Update chart dependencies
	@for dir in $(CHART_DIRS); do
		helm dependency update $$dir 2>/dev/null || true
	done

# ── Clean ───────────────────────────────────────────────────────────

.PHONY: clean
clean: ## Remove packaged charts and temp files
	@rm -rf docs/*.tgz docs/index.yaml /tmp/helm-charts/

# ── Help ────────────────────────────────────────────────────────────

.PHONY: help
help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

.DEFAULT_GOAL := help
