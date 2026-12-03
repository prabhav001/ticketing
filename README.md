# Ticketing

> Flash-sale event booking that never sells the same seat twice.

[![CI](https://github.com/prabhav001/ticketing/actions/workflows/ci.yml/badge.svg)](https://github.com/prabhav001/ticketing/actions/workflows/ci.yml)
![Java 21](https://img.shields.io/badge/Java-21-orange) ![License: MIT](https://img.shields.io/badge/license-MIT-blue)

**Status:** 🚧 under active development — Phase 0 (skeleton, Compose with 3 replicas, CI) complete.
**Live demo:** _coming soon_ · **Architecture:** [docs/architecture.md](docs/architecture.md)

<!-- ![Seat selection and checkout](docs/img/demo.gif) -->

## Correctness under load

Not measured yet. Flash sale: N concurrent users racing for 1,000 seats on 3 API replicas. Method: [docs/benchmarks.md](docs/benchmarks.md).

| Metric | Result |
|---|---|
| Seats sold more than once | _pending_ |
| Payments charged more than once | _pending_ |
| Successful holds per second | _pending_ |
| Hold latency p50 / p95 | _pending_ |
| 5xx error rate | _pending_ |

## Features

- Reserved seating and general admission, 10-minute seat holds with automatic expiry
- Waiting room that admits users at a controlled rate when a sale opens
- Idempotent checkout and payments (Idempotency-Key header, signed webhooks, reconciliation)
- Tickets emailed with QR codes; each ticket can be checked in exactly once
- Admin console: venues, seat maps, events, live sales

## Architecture

<!-- ![Architecture](docs/img/architecture.png) -->

A Spring Boot **modular monolith** (module boundaries verified by Spring Modulith) running as multiple replicas. PostgreSQL is the single source of truth for seats; Redis handles admission and rate limiting; domain events flow through a transactional outbox to Kafka.

| Module | Responsibility |
|---|---|
| `identity` | Users, login, JWT issuing |
| `catalog` | Venues, seat maps, events, GA ticket types |
| `admission` | Waiting room, rate limiting (Redis) |
| `inventory` | Seat holds, GA counters, hold expiry |
| `ordering` | Orders, checkout, idempotency keys |
| `payment` | Gateway client, signed webhooks, reconciliation |
| `ticket` | Issued tickets, QR codes, check-in |
| `notification` | Kafka consumers, ticket emails |
| `outbox` | Transactional outbox → Kafka |
| `shared` | Security, errors, clock, ids |

Why a modular monolith and not microservices? See [ADR-0001](docs/adr/0001-modular-monolith.md).
How seat allocation strategies compare under contention: [docs/concurrency-experiments.md](docs/concurrency-experiments.md).

## Tech stack

Java 21 · Spring Boot 4 · Spring Security · Spring Data JPA · PostgreSQL · Flyway · Redis · Kafka (Redpanda locally) · Spring Modulith · Testcontainers · React + TypeScript · Docker · Kubernetes · Helm · Prometheus · OpenTelemetry

## Quick start

Requirements: Docker + Compose v2, make.

```bash
git clone https://github.com/prabhav001/ticketing && cd ticketing
cp .env.example .env
make up       # Postgres, Redis, Redpanda, Mailpit, 3 app replicas behind nginx, web
```

| URL | What |
|---|---|
| http://localhost:5173 | Web app |
| http://localhost:8080/actuator/health/readiness | Readiness (through the load balancer) |
| http://localhost:8025 | Mailpit (ticket emails) |
| http://localhost:8081 | Redpanda Console (topics) |

The `X-Upstream` response header shows which replica answered.

### Developing without Docker Compose

Requirements: JDK 21, Gradle 9 (or generate a wrapper once with `gradle wrapper`), Node 22 + pnpm, Docker for Testcontainers.

```bash
make test        # backend: unit + Modulith + Testcontainers integration tests; web: vitest
```

## API overview

| Method | Path | Purpose | Status |
|---|---|---|---|
| GET | `/actuator/health/**`, `/actuator/prometheus` | Probes and metrics | ✅ |
| GET | `/api/v1/events`, `/api/v1/events/{id}/seats` | Browse events, live seat map | Phase 2 |
| POST | `/api/v1/events/{id}/admission` | Join the waiting room / get admission token | Phase 4 |
| POST | `/api/v1/events/{id}/holds` | Hold seats for 10 minutes | Phase 3 |
| POST | `/api/v1/orders` | Create order from a hold (`Idempotency-Key` required) | Phase 5 |
| POST | `/api/v1/orders/{id}/payments` | Pay (`Idempotency-Key` required) | Phase 5 |
| POST | `/api/v1/webhooks/payments` | Gateway webhook (HMAC-signed) | Phase 5 |
| POST | `/api/v1/checkin` | Scan a ticket QR code | Phase 7 |

## Testing

```bash
make test        # unit, integration (Testcontainers) and concurrency tests
make loadtest    # k6 flash-sale scenario
make verify      # SQL invariant checks: no double-sold seats, no double charges
```

## Roadmap

- [x] Phase 0 — skeleton, Compose (3 replicas), CI
- [ ] Phase 1 — domain model + schema
- [ ] Phase 2 — auth + catalog
- [ ] Phase 3 — seat holds + concurrency experiments
- [ ] Phase 4 — waiting room + rate limiting
- [ ] Phase 5 — orders + idempotent payments
- [ ] Phase 6 — outbox, Kafka, notifications
- [ ] Phase 7 — tickets + check-in
- [ ] Phase 8 — frontend
- [ ] Phase 9 — observability, Kubernetes deployment

## License

MIT
