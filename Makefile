SHELL := /bin/bash

COMPOSE_PROJECT := matcha_42
COMPOSE_DEV := docker compose -f docker-compose.yml -p $(COMPOSE_PROJECT)
SERVICE ?=

.DEFAULT_GOAL := help

.PHONY: help bootstrap hooks verify verify-fast install up dev down stop restart logs ps build config clean fclean re secrets-encrypt secrets-decrypt secrets-update-keys

help: ## Show available targets
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z0-9_-]+:.*?## / {printf "  \033[36m%-22s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

bootstrap: ## Create .env from example and enable Git hooks
	@bash scripts/bootstrap.sh

hooks: ## Enable versioned Git hooks in .githooks/
	@bash scripts/install-hooks.sh

verify: ## Run full local verification (same checks as CI)
	@bash scripts/verify.sh

verify-fast: ## Run fast local verification (API typecheck + tests)
	@bash scripts/verify.sh --fast

install: ## Install app dependencies from lockfiles
	@pnpm --dir apps/api install --frozen-lockfile
	@pnpm --dir apps/web install --frozen-lockfile

up: ## Build and start the development stack in the background
	@$(COMPOSE_DEV) up -d --build --remove-orphans
	@echo "Development stack is running on http://localhost:8080"

dev: ## Build and start the development stack attached to logs
	@$(COMPOSE_DEV) up --build --remove-orphans

down: ## Stop the development stack
	@$(COMPOSE_DEV) down --remove-orphans

stop: ## Stop running development containers without removing them
	@$(COMPOSE_DEV) stop

restart: ## Restart development services
	@$(COMPOSE_DEV) restart

logs: ## Follow logs (optionally: make logs SERVICE=backend)
	@$(COMPOSE_DEV) logs -f --tail=100 $(SERVICE)

ps: ## List development containers
	@$(COMPOSE_DEV) ps

build: ## Build development images (optionally: make build SERVICE=backend)
	@$(COMPOSE_DEV) build $(SERVICE)

config: ## Validate development and production Compose configuration
	@VERSION=0.0.0 APP_ENV_FILE=./.env.example docker compose --env-file .env.example -f docker-compose.yml config -q
	@VERSION=0.0.0 APP_ENV_FILE=./.env.example docker compose --env-file .env.example -f docker-compose.prod.yml config -q
	@echo "Compose configuration is valid."

clean: ## Stop the stack and remove its volumes
	@$(COMPOSE_DEV) down -v --remove-orphans

fclean: clean ## Remove volumes and locally built development images
	@$(COMPOSE_DEV) down -v --rmi local --remove-orphans

re: clean up ## Recreate the development stack from scratch

secrets-encrypt: ## Encrypt .env.prod to .sops.enc/.env.prod.enc (manual backup only)
	@bash scripts/sops.sh encrypt

secrets-decrypt: ## Decrypt .sops.enc/.env.prod.enc to .env.prod (requires age key)
	@bash scripts/sops.sh decrypt

secrets-update-keys: ## Re-encrypt .sops.enc/.env.prod.enc for the current age recipient
	@bash scripts/sops.sh update-keys
