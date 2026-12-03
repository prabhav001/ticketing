-- Run after every load test: every query must return 0 rows.
-- Tables are created in Phase 1 (V2__domain.sql); until then this script fails harmlessly.
\echo 'seats with more than one ticket'
SELECT event_seat_id FROM tickets GROUP BY event_seat_id HAVING count(*) > 1;

\echo 'GA ticket types over capacity'
SELECT id FROM ticket_types WHERE sold + held > capacity;

\echo 'orders with more than one successful payment'
SELECT order_id FROM payments WHERE status = 'SUCCEEDED' GROUP BY order_id HAVING count(*) > 1;

\echo 'seats marked SOLD with no ticket issued'
SELECT s.id FROM event_seats s
LEFT JOIN tickets t ON t.event_seat_id = s.id
WHERE s.status = 'SOLD' AND t.id IS NULL;
