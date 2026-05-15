IMAGE_NAME ?= workbench-foundry
WORKSPACE  ?= $(CURDIR)

.DEFAULT_GOAL := help

help: ## Print available targets
	@awk 'BEGIN{FS=":.*##"} /^[a-zA-Z_-]+:.*##/ {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build: ## Build the Dev Container image
	docker build -t $(IMAGE_NAME) .

run: ## Run the container with the workspace mounted
	docker run --rm -it -v $(WORKSPACE):/workspaces/foundry $(IMAGE_NAME)

test: ## Run dotnet test inside the container
	docker run --rm -v $(WORKSPACE):/workspaces/foundry $(IMAGE_NAME) dotnet test

lint: ## Run dotnet format --verify-no-changes (no-op outside the Dev Container)
	@if [ -z "$$REMOTE_CONTAINERS" ] && [ -z "$$CODESPACES" ] && [ ! -f /.dockerenv ]; then \
	    echo "lint: skipped (run inside the Dev Container)"; \
	else dotnet format --verify-no-changes; fi

format: ## Run dotnet format (no-op outside the Dev Container)
	@if [ -z "$$REMOTE_CONTAINERS" ] && [ -z "$$CODESPACES" ] && [ ! -f /.dockerenv ]; then \
	    echo "format: skipped (run inside the Dev Container)"; \
	else dotnet format; fi

clean: ## Remove build artefacts
	-dotnet clean 2>/dev/null || true
	-docker image rm $(IMAGE_NAME) 2>/dev/null || true

.PHONY: help build run test lint format clean
