# Runbook

_Filled in during Phase 9. One section per alert._

## Holds conflict rate spikes

Expected during a flash sale. Check that 5xx stays near zero and the waiting room is admitting users at the configured rate.

## Payment circuit breaker open

1. Check the gateway's health and latency dashboard.
2. Orders stay `PENDING_PAYMENT`; reconciliation resolves them once the gateway recovers.

## Kafka consumer lag growing

1. Check notification consumer logs for repeated failures on one event id.
2. Inspect `orders.v1.DLT`; fix and replay.
