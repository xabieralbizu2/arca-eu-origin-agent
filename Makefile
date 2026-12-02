# ARCA shortcuts. Run `make` with no arguments to list them.

.DEFAULT_GOAL := help
UV ?= uv

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

setup: ## Install everything into .venv with uv (training, RAG, agent, dev)
	$(UV) sync --extra train --extra rag --extra agent

setup-min: ## Install only what the API and the tests need
	$(UV) sync

lock: ## Regenerate uv.lock after changing pyproject.toml
	$(UV) lock

test: ## Run the tests
	$(UV) run pytest

lint: ## Check style with ruff
	$(UV) run ruff check .
	$(UV) run ruff format --check .

format: ## Format the code with ruff
	$(UV) run ruff format .
	$(UV) run ruff check --fix .

check-gpu: ## Check the GPU and the libraries
	$(UV) run arca-check-gpu

smoke: ## Tiny GRPO training run on the GPU (10-15 min)
	$(UV) run arca-smoke

smoke-dry: ## Installation check on CPU with a tiny model (~1 min)
	$(UV) run arca-smoke --dry-run

api: ## Run the API locally with auto-reload
	$(UV) run uvicorn api.app:app --host 0.0.0.0 --port 8000 --reload $$(test -f .env && echo --env-file .env)

build: ## Build the Docker image
	docker compose build

docker-check-gpu: ## Check the GPU inside the container
	docker compose run --rm check-gpu

docker-smoke: ## Smoke test inside the container
	docker compose run --rm smoke

docker-api: ## Run the API inside the container
	docker compose up api

shell: ## Interactive shell with GPU inside the container
	docker compose run --rm train

.PHONY: help setup setup-min lock test lint format check-gpu smoke smoke-dry api build docker-check-gpu docker-smoke docker-api shell
