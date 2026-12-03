COMPOSE := docker compose -f deploy/compose/docker-compose.yml

.PHONY: help up down logs ps test test-backend test-web lint seed loadtest verify

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-12s %s\n", $$1, $$2}'

up: ## Start Postgres, Redis, Redpanda, Mailpit, 3 app replicas behind nginx, web
	$(COMPOSE) up -d --build

down: ## Stop everything (keeps volumes)
	$(COMPOSE) down

logs: ## Follow logs
	$(COMPOSE) logs -f

ps: ## Show running services
	$(COMPOSE) ps

test: test-backend test-web ## Run all tests

test-backend: ## Unit, integration (Testcontainers) and modularity tests
	cd backend && gradle test

test-web:
	cd web && pnpm test

lint: ## Frontend lint + typecheck (backend: compiler warnings in gradle build)
	cd web && pnpm lint && pnpm typecheck

seed: ## Demo venue, event with 1,000 seats, admin + user (Phase 2)
	@echo "seed: implemented in Phase 2 (scripts/seed_event.sh)"

loadtest: ## k6 flash-sale scenario (Phase 9)
	k6 run loadtest/k6/flash-sale.js

verify: ## SQL invariant checks after a load test
	$(COMPOSE) exec -T postgres psql -U ticketing -d ticketing -f - < scripts/verify_invariants.sql
