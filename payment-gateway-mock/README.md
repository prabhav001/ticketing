# payment-gateway-mock

A deliberately unreliable payment gateway used in development, tests and load tests (built in Phase 5).

| Endpoint | Purpose |
|---|---|
| `POST /payments` | Create a payment (idempotent on the `Idempotency-Key` header) |
| `GET /payments/{id}` | Payment status (used by reconciliation) |
| `POST /refunds` | Refund a payment |

Webhooks are sent to the app's `/api/v1/webhooks/payments`, signed with HMAC-SHA256 over `timestamp.body`.

**Chaos settings (environment variables):**

| Variable | Default | Effect |
|---|---|---|
| `FAILURE_RATE` | `0.0` | Share of payments that fail |
| `LATENCY_MS` | `0` | Added response latency |
| `DUPLICATE_WEBHOOK_RATE` | `0.0` | Share of webhooks sent twice |
| `OUT_OF_ORDER_RATE` | `0.0` | Share of webhooks delivered out of order |
| `DROP_WEBHOOK_RATE` | `0.0` | Share of webhooks never sent (tests reconciliation) |
