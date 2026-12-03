-- Baseline migration. Phase 1 adds the domain schema in V2__domain.sql
-- (events, event_seats, ticket_types, holds, orders, payments, tickets, outbox, ...).
CREATE EXTENSION IF NOT EXISTS pgcrypto; -- gen_random_uuid()
