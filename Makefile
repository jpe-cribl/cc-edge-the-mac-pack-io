SHELL := /bin/bash

PACK_NAME := $(shell jq -r '.name // "unknown-pack"' package.json 2>/dev/null)
PACK_VERSION := $(shell jq -r '.version // "0.0.0"' package.json 2>/dev/null)
CRBL_FILE := $(PACK_NAME)-$(PACK_VERSION).crbl
SHARED_REPO := https://github.com/jpe-cribl/.github.git
SHARED_DIR := .gh-shared
HARNESS_DIR := $(SHARED_DIR)/harness

.PHONY: help install build docker-up docker-down shared-harness test typecheck lint format validate clean

help: ## Show this help
	@grep -hE '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'

shared-harness: ## Clone or reuse the shared harness at tag v0
	@if [ -d "$(SHARED_DIR)/.git" ]; then \
		git -C "$(SHARED_DIR)" fetch --depth 1 --force origin tag v0 && \
		git -C "$(SHARED_DIR)" checkout --detach FETCH_HEAD; \
	else \
		git clone --depth 1 --branch v0 "$(SHARED_REPO)" "$(SHARED_DIR)"; \
	fi

install: shared-harness ## Install shared harness dependencies and pre-commit hook
	lefthook install
	cd "$(HARNESS_DIR)" && pnpm install

build: ## Build .crbl artifact (mirrors the shared release workflow)
	@INCLUDE="data default package.json README.md"; \
	[[ -f LICENSE ]] && INCLUDE="$$INCLUDE LICENSE"; \
	tar -czf "$(CRBL_FILE)" $$INCLUDE
	@echo "Built: $(CRBL_FILE)"
	@du -h "$(CRBL_FILE)"

docker-up: ## Start cribl/cribl Docker container (Stream supports both Edge and Stream packs)
	docker compose up -d
	@echo "Waiting for Cribl to be ready..."
	@for i in $$(seq 1 30); do \
		if curl -fsS http://localhost:9000/api/v1/health >/dev/null 2>&1; then \
			echo "Cribl is ready"; exit 0; \
		fi; \
		sleep 2; \
	done; \
	echo "ERROR: Cribl did not become ready in 60s"; \
	docker compose logs cribl; \
	exit 1

docker-down: ## Stop and remove the container
	docker compose down -v

test: install ## Run shared Vitest harness (requires Docker; run 'make docker-up' first)
	cd "$(HARNESS_DIR)" && PACK_DIR="$(CURDIR)" pnpm exec vitest run

typecheck: install ## Type-check the shared harness
	cd "$(HARNESS_DIR)" && pnpm run typecheck

lint: install ## Lint the shared harness with Biome
	cd "$(HARNESS_DIR)" && pnpm run lint

format: install ## Format the shared harness with Biome
	cd "$(HARNESS_DIR)" && pnpm run format

validate: build ## Build pack and remind to run the structural pack validator
	@echo ""
	@echo "Pack built: $(CRBL_FILE)"
	@echo ""
	@echo "Run your structural pack validator against $(CRBL_FILE) before opening a PR."

clean: ## Remove build artifacts, harness dependencies, and stop Docker
	rm -f *.crbl
	rm -rf "$(HARNESS_DIR)/node_modules" "$(HARNESS_DIR)/dist"
	-docker compose down -v 2>/dev/null
