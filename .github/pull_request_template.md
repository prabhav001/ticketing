## What

<!-- One or two sentences. Link the issue: Closes #123 -->

## Why

## How it was tested

- [ ] Unit / domain tests
- [ ] Integration tests (Testcontainers)
- [ ] Concurrency tests for any change touching holds, orders, payments or check-in
- [ ] Manually with `make up` (3 replicas)

## Checklist

- [ ] Invariants in `docs/concurrency-experiments.md` still hold
- [ ] Flyway migration is backward-compatible
- [ ] No cross-module access (Modulith verification passes)
