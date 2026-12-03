<div align="center">

# 🎟️ Ticketing

### Flash-sale event booking that never sells the same seat twice.

[![CI](https://github.com/prabhav001/ticketing/actions/workflows/ci.yml/badge.svg)](https://github.com/prabhav001/ticketing/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Status](https://img.shields.io/badge/status-phase%200%20complete-orange)

![Java](https://img.shields.io/badge/Java_21-ED8B00?logo=openjdk&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring_Boot_4-6DB33F?logo=springboot&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white)
![Redis](https://img.shields.io/badge/Redis-DC382D?logo=redis&logoColor=white)
![Kafka](https://img.shields.io/badge/Kafka-231F20?logo=apachekafka&logoColor=white)
![React](https://img.shields.io/badge/React_+_TS-20232A?logo=react&logoColor=61DAFB)

**[Architecture](docs/architecture.md)** · **[Concurrency experiments](docs/concurrency-experiments.md)** · **[Design decisions](docs/adr)** · **[Benchmarks](docs/benchmarks.md)** · **Live demo:** _coming soon_

</div>

<!-- ![Seat selection and checkout](docs/img/demo.gif) -->

> [!NOTE]
> 🚧 **Under active development.** Phase 0 (skeleton, Compose with 3 replicas, CI) is done. See the [roadmap](#-roadmap).

---

## 🎯 The promise

When a sale opens, thousands of users race for the same seats. The system has three jobs:

<table>
<tr>
<td align="center" width="33%">🪑<br/><b>Never sell a seat twice</b><br/><sub>One conditional SQL statement per seat change; correctness doesn't depend on Redis or on the replica count</sub></td>
<td align="center" width="33%">💳<br/><b>Never charge twice</b><br/><sub>Idempotency keys, HMAC-signed webhooks and reconciliation against a deliberately chaotic gateway</sub></td>
<td align="center" width="33%">🌊<br/><b>Stay up under the crowd</b><br/><sub>A waiting room and Redis rate limits protect the database at sale open</sub></td>
</tr>
</table>

### Correctness under load

> Not measured yet. Scenario: N concurrent users racing for 1,000 seats on 3 API replicas. Method: [docs/benchmarks.md](docs/benchmarks.md).

| Metric | Result |
|---|:---:|
| Seats sold more than once | _pending_ |
| Payments charged more than once | _pending_ |
| Successful holds per second | _pending_ |
| Hold latency p50 / p95 | _pending_ |
| 5xx error rate | _pending_ |

## ✨ Features

- 🪑 **Reserved seating and general admission** with 10-minute seat holds (up to 8 seats) that expire automatically
- 🚪 **Waiting room** that admits users at a controlled rate when a sale opens
- 💳 **Idempotent checkout and payments**: `Idempotency-Key` header, signed webhooks, reconciliation
- 📧 **Tickets by email with QR codes**; each ticket can be checked in exactly once
- 🛠️ **Admin console**: venues, seat maps, events, live sales

## 🏗️ Architecture

A Spring Boot **modular monolith** (module boundaries verified by Spring Modulith), running as multiple replicas. **PostgreSQL is the single source of truth for seats.** Redis protects the database from the crowd, and domain events flow through a transactional outbox to Kafka.

```mermaid
flowchart LR
    U([👤 Users]) --> LB[nginx / Ingress]
    LB --> A1[App replica 1]
    LB --> A2[App replica 2]
    LB --> A3[App replica 3]
    A1 & A2 & A3 -- "seat holds, orders<br/>(conditional SQL)" --> PG[(PostgreSQL<br/>source of truth)]
    A1 & A2 & A3 -- "waiting room,<br/>rate limits (Lua)" --> RD[(Redis)]
    A1 & A2 & A3 <-- "charge / signed webhooks" --> GW[Payment gateway<br/>mock with chaos]
    PG -- transactional outbox --> K[[Kafka]]
    K --> N[Notifications<br/>QR ticket emails]
```

<details>
<summary><b>🧩 Modules</b></summary>

<br/>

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

Every module has the same layout, so reviewers learn it once:

```text
inventory/
├── api/              REST controllers + request/response DTOs
├── application/      use-case services; @Transactional lives here
├── domain/           entities, value objects, domain exceptions (no Spring imports)
└── infrastructure/   JPA repositories, JdbcClient SQL, Redis adapters
```

</details>

📐 *Why a modular monolith and not microservices?* See [ADR-0001](docs/adr/0001-modular-monolith.md).
⚔️ *How do seat-allocation strategies compare under contention?* See [docs/concurrency-experiments.md](docs/concurrency-experiments.md).

## 🧰 Tech stack

| Layer | Choice |
|---|---|
| **Runtime** | Java 21 (virtual threads) · Spring Boot 4 · Spring Web MVC · springdoc-openapi |
| **Persistence** | PostgreSQL · Spring Data JPA · JdbcClient for hot paths · Flyway |
| **Boundaries** | Spring Modulith (`ApplicationModules.verify()` in CI) |
| **Coordination** | Redis (Lua scripts) · ShedLock |
| **Events** | Apache Kafka via Spring Kafka (Redpanda locally) |
| **Resilience** | Resilience4j: timeouts, retries, circuit breaker |
| **Security** | Spring Security OAuth2 Resource Server · RS256 JWT |
| **Observability** | Micrometer + Prometheus · OpenTelemetry · JSON logs |
| **Testing** | JUnit 5 · AssertJ · Testcontainers · k6 |
| **Frontend** | React · TypeScript · Vite |

## 🚀 Quick start

**Requirements:** Docker + Compose v2, `make`.

```bash
git clone https://github.com/prabhav001/ticketing && cd ticketing
cp .env.example .env
make up       # Postgres, Redis, Redpanda, Mailpit, 3 app replicas behind nginx, web
```

| URL | What |
|---|---|
| http://localhost:5173 | 🖥️ Web app |
| http://localhost:8080/actuator/health/readiness | ✅ Readiness (through the load balancer) |
| http://localhost:8025 | 📧 Mailpit (ticket emails) |
| http://localhost:8081 | 📨 Redpanda Console (topics) |

> [!TIP]
> The `X-Upstream` response header shows which replica answered. Compose runs 3 replicas from day 1, so concurrency bugs show up locally, not in production.

<details>
<summary><b>🛠️ Developing without Docker Compose</b></summary>

<br/>

**Requirements:** JDK 21, Gradle 9 (or generate a wrapper once with `gradle wrapper`), Node 22 + pnpm, Docker for Testcontainers.

```bash
make test        # backend: unit + Modulith + Testcontainers integration tests; web: vitest
```

</details>

## 📡 API overview

| Method | Path | Purpose | Status |
|---|---|---|:---:|
| `GET` | `/actuator/health/**` · `/actuator/prometheus` | Probes and metrics | ✅ |
| `GET` | `/api/v1/events` · `/api/v1/events/{id}/seats` | Browse events, live seat map | Phase 2 |
| `POST` | `/api/v1/events/{id}/admission` | Join the waiting room / get an admission token | Phase 4 |
| `POST` | `/api/v1/events/{id}/holds` | Hold seats for 10 minutes | Phase 3 |
| `POST` | `/api/v1/orders` | Create an order from a hold (`Idempotency-Key` required) | Phase 5 |
| `POST` | `/api/v1/orders/{id}/payments` | Pay (`Idempotency-Key` required) | Phase 5 |
| `POST` | `/api/v1/webhooks/payments` | Gateway webhook (HMAC-signed) | Phase 5 |
| `POST` | `/api/v1/checkin` | Scan a ticket QR code | Phase 7 |

## 🧪 Testing

```bash
make test        # unit, integration (Testcontainers) and concurrency tests
make loadtest    # k6 flash-sale scenario
make verify      # SQL invariant checks: no double-sold seats, no double charges
```

## 🗺️ Roadmap

- [x] **Phase 0:** skeleton, Compose (3 replicas), CI
- [ ] **Phase 1:** domain model + schema
- [ ] **Phase 2:** auth + catalog
- [ ] **Phase 3:** seat holds + concurrency experiments
- [ ] **Phase 4:** waiting room + rate limiting
- [ ] **Phase 5:** orders + idempotent payments
- [ ] **Phase 6:** outbox, Kafka, notifications
- [ ] **Phase 7:** tickets + check-in
- [ ] **Phase 8:** frontend
- [ ] **Phase 9:** observability, Kubernetes deployment

## 📁 Project structure

```text
ticketing/
├── backend/                Spring Boot modular monolith (Gradle, Kotlin DSL)
├── payment-gateway-mock/   Mock gateway that fails, times out and duplicates webhooks on purpose
├── web/                    React + TypeScript frontend
├── deploy/                 Docker Compose (3 replicas + nginx) and Helm chart
├── loadtest/               k6 flash-sale scenarios
├── scripts/                Seeding and SQL invariant checks
└── docs/                   Architecture, ADRs, concurrency experiments, threat model, runbook
```

## 🔗 Related repos

| Repo | What |
|---|---|
| [docflow](https://github.com/prabhav001/docflow) | Bulk document ingestion with hybrid keyword + semantic search |
| [platform-infra](https://github.com/prabhav001/platform-infra) | Terraform, Kubernetes, observability and recovery for both apps |
| [gitops](https://github.com/prabhav001/gitops) | Desired cluster state, synced by Argo CD |

## 📜 License

[MIT](LICENSE)
