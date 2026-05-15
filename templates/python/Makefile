IMAGE_NAME ?= workbench-python
WORKSPACE  ?= $(CURDIR)

.DEFAULT_GOAL := help

help: ## Print available targets
	@awk 'BEGIN{FS=":.*##"} /^[a-zA-Z_-]+:.*##/ {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build: ## Build the Dev Container image
	docker build -t $(IMAGE_NAME) .

run: ## Run the container with the workspace mounted
	docker run --rm -it -v $(WORKSPACE):/workspaces/python $(IMAGE_NAME)

test: ## Run pytest inside the container
	docker run --rm -v $(WORKSPACE):/workspaces/python $(IMAGE_NAME) python -m pytest

lint: ## Run ruff (no-op outside the Dev Container)
	@if [ -z "$$REMOTE_CONTAINERS" ] && [ -z "$$CODESPACES" ] && [ ! -f /.dockerenv ]; then \
	    echo "lint: skipped (run inside the Dev Container)"; \
	else ruff check .; fi

format: ## Run black (no-op outside the Dev Container)
	@if [ -z "$$REMOTE_CONTAINERS" ] && [ -z "$$CODESPACES" ] && [ ! -f /.dockerenv ]; then \
	    echo "format: skipped (run inside the Dev Container)"; \
	else black .; fi

clean: ## Remove build artefacts
	-find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	-find . -type d -name .pytest_cache -exec rm -rf {} + 2>/dev/null || true
	-find . -type d -name '*.egg-info' -exec rm -rf {} + 2>/dev/null || true
	-docker image rm $(IMAGE_NAME) 2>/dev/null || true

.PHONY: help build run test lint format clean
