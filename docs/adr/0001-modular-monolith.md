# ADR-0001: Modular monolith instead of microservices

- **Status:** accepted
- **Date:** 2026-12-03

## Context

Booking touches catalog, inventory, ordering, payment and tickets. Holding seats and converting them into paid orders must be consistent, and the team is one person.

## Decision

Build one Spring Boot application split into modules (`identity`, `catalog`, `admission`, `inventory`, `ordering`, `payment`, `ticket`, `notification`, `outbox`, `shared`). Modules talk only through each module's public API or domain events. Spring Modulith verifies the boundaries in CI. The app runs as 3+ stateless replicas.

## Alternatives considered

| Option | Pros | Cons |
|---|---|---|
| Microservices per module | Independent deploys and scaling | Distributed transactions (sagas) for every booking, network failures, much more ops |
| Unstructured monolith | Fastest to start | Boundaries erode; hard to split later |
| **Modular monolith** | Local transactions where consistency matters, enforced boundaries, easy to split later | One deployable; modules scale together |

## Consequences

- Seat holds and order confirmation use plain database transactions.
- Events still flow through an outbox to Kafka, so a module could be extracted later without changing its contracts.
- Revisit if one module needs very different scaling (e.g. notifications) or a separate team owns it.
