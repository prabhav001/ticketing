# Threat model

_Completed in Phases 2–5._

| Threat | Example | Mitigation |
|---|---|---|
| Bots / scalpers | Scripts hammering holds at sale start | Waiting room, signed admission tokens, per-user rate limits, max 8 seats per hold |
| IDOR | Reading another user's order by id | Object-level authorisation on every `{id}` endpoint; tests |
| Webhook spoofing | Fake "payment succeeded" call | HMAC-SHA256 signature, constant-time compare, 5-minute timestamp window |
| Replay | Re-sending a webhook or checkout | `processed_events`, idempotency keys |
| Price tampering | Client sends a lower total | Prices computed on the server only |
| Ticket forgery | Guessing QR codes | 128-bit random codes, stored hashed, one-time check-in |
