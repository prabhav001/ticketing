# Architecture

## Principles

1. **Postgres decides who gets a seat.** Every seat change is a single conditional statement; correctness never depends on Redis or on how many replicas run.
2. **Redis protects the database from the crowd**: waiting room, rate limits, seat-map cache. Losing Redis resets queues, never sells a seat twice.
3. **Kafka carries what happened** (order confirmed, refunded) to consumers through a transactional outbox.
4. **Every retryable request is idempotent**: holds, orders, payments, webhooks, check-in.

## Booking flow

1. User joins the waiting room and receives a signed admission token.
2. `POST /holds` locks the requested seats in id order and marks them `HELD` for 10 minutes (409 if any are taken).
3. `POST /orders` creates an order from the hold (Idempotency-Key).
4. `POST /orders/{id}/payments` charges via the gateway (Resilience4j timeout, retries, circuit breaker).
5. The signed webhook confirms payment; one transaction marks seats `SOLD`, creates tickets and writes `OrderConfirmed` to the outbox.
6. The relay publishes to Kafka; the notification consumer emails the tickets.

## Diagram

Add `docs/img/architecture.png` (export from the build guide's diagram). Spring Modulith also generates component diagrams in CI (artifact `module-docs`).
