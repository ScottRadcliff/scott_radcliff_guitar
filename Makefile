.DEFAULT_GOAL := help

COMPOSE ?= docker compose
APP_SERVICE ?= app
DB_SERVICE ?= db
DB_USER ?= postgres
DB_NAME ?= scott_radcliff_guitar_dev

.PHONY: help build rebuild pull up dev start stop restart down reset ps logs logs-app logs-db \
	shell db-shell mix run deps test format setup migrate rollback seed

help: ## Show the available commands
	@awk 'BEGIN {FS = ":.*## "; print "Usage: make <target>\n"} /^[a-zA-Z0-9_-]+:.*## / {printf "  %-12s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build: ## Build the service images
	$(COMPOSE) build

rebuild: ## Rebuild the service images without using the cache
	$(COMPOSE) build --no-cache

pull: ## Pull the latest base/service images
	$(COMPOSE) pull

up: ## Build and start all services in the foreground
	$(COMPOSE) up --build

dev: ## Build and start all services in the foreground
	$(COMPOSE) up --build

start: ## Start existing stopped containers
	$(COMPOSE) start

stop: ## Stop services without removing their containers
	$(COMPOSE) stop

restart: ## Restart all services
	$(COMPOSE) restart

down: ## Stop and remove containers and networks
	$(COMPOSE) down --remove-orphans

reset: ## Remove containers, networks, and all project volumes (deletes database data)
	$(COMPOSE) down --volumes --remove-orphans

ps: ## Show service status
	$(COMPOSE) ps

logs: ## Follow logs for all services (TAIL=100 by default)
	$(COMPOSE) logs --follow --tail=$(or $(TAIL),100)

logs-app: ## Follow application logs (TAIL=100 by default)
	$(COMPOSE) logs --follow --tail=$(or $(TAIL),100) $(APP_SERVICE)

logs-db: ## Follow database logs (TAIL=100 by default)
	$(COMPOSE) logs --follow --tail=$(or $(TAIL),100) $(DB_SERVICE)

shell: ## Open a shell in the running app container
	$(COMPOSE) exec $(APP_SERVICE) sh

db-shell: ## Open psql in the running database container
	$(COMPOSE) exec $(DB_SERVICE) psql -U $(DB_USER) -d $(DB_NAME)

mix: ## Run a Mix command in the app container (example: make mix CMD="phx.routes")
	$(COMPOSE) exec $(APP_SERVICE) mix $(CMD)

run: ## Run a one-off app command (example: make run CMD="mix test")
	$(COMPOSE) run --rm $(APP_SERVICE) $(CMD)

deps: ## Fetch Elixir dependencies in the app container
	$(COMPOSE) exec $(APP_SERVICE) mix deps.get

test: ## Run the test suite in the app container
	$(COMPOSE) exec $(APP_SERVICE) mix test

format: ## Format the code in the app container
	$(COMPOSE) exec $(APP_SERVICE) mix format

setup: ## Run the application setup task in the app container
	$(COMPOSE) exec $(APP_SERVICE) mix setup

migrate: ## Run pending database migrations
	$(COMPOSE) exec $(APP_SERVICE) mix ecto.migrate

rollback: ## Roll back the latest database migration
	$(COMPOSE) exec $(APP_SERVICE) mix ecto.rollback

seed: ## Run the database seeds
	$(COMPOSE) exec $(APP_SERVICE) mix run priv/repo/seeds.exs
