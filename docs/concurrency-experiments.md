# Concurrency experiments

_Filled in during Phase 3._ Three `SeatAllocator` strategies are benchmarked with the same k6 flash sale.

## Invariants (must hold for every strategy)

| Invariant | Enforced by |
|---|---|
| A seat is sold at most once | Conditional hold update + `unique(event_seat_id)` on tickets |
| GA never exceeds capacity | `check (sold + held <= capacity)` + guarded update |
| One active hold per user per event | Partial unique index on holds |
| An order is paid at most once | `unique(gateway_payment_id)`, conditional transition |
| A ticket checks in once | `checked_in_at IS NULL` conditional update |

## Strategies

| Strategy | Idea |
|---|---|
| A. Pessimistic | Ordered `SELECT … FOR UPDATE` + conditional update |
| B. Optimistic | `WHERE version = :v`, retry on conflict |
| C. Redis pre-reservation | Lua script claims seats in Redis, then writes Postgres |

## Results

| Strategy | Replicas | Oversells | Holds/s | p95 (ms) | Conflict / retry rate |
|---|---|---|---|---|---|
| A | 3 | | | | |
| B | 3 | | | | |
| C | 3 | | | | |

## Decision

_See ADR once measured._
