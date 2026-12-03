# Benchmarks

_No results yet. Every result must state its environment and method._

## Environment

| Item | Value |
|---|---|
| Cluster / nodes | |
| App replicas, vCPU / RAM each | |
| Database | |
| Date | |

## Flash-sale scenario

1. Seed one event: 1,000 reserved seats + one GA type with 2,000 tickets.
2. k6 `ramping-arrival-rate`: waiting room → admission → hold 1–4 seats → order → pay.
3. Mock gateway: 10% failures, 300 ms latency, 5% duplicate webhooks.
4. After the run: `make verify` — every invariant query must return 0 rows.

## Results

_Pending._
