# QueueLess Phase 8 — Load Testing & Concurrency Methodology

## 1. Status & Infrastructure Scope
- **Live HTTP/k6 Load Execution**: **Not Executed** on production (`liokymyjqyurwhxvheml`) per Phase 8 strict rule #5 ("Never run destructive load tests against production"), and no local Docker/k6 staging cluster is installed on the Windows host.
- **Defined Staging Workloads** (ready for k6 execution against a dedicated staging Supabase project):
  - Workload 1 (Normal): 100 concurrent customers across multiple hospitals.
  - Workload 2 (Busy Hospital): 500 concurrent customers, frequent status transitions.
  - Workload 3 (High Traffic): 1,000 simulated concurrent customers.
  - Workload 4 (Queue Surge): Concurrent `join_queue` calls testing `p_idempotency_key` uniqueness and `queue_position_number` ordering.
  - Workload 5 (Realtime Stress): Simultaneous WebSocket subscriptions and reconnection recovery.

## 2. Queue Engine Concurrency Guarantees (Verified in SQL)
- `join_queue`: Transactional idempotency via `p_idempotency_key` preventing duplicate ticket creation on retries.
- `call_next_customer`: Uses `SELECT ... FOR UPDATE SKIP LOCKED` on `queue_tickets` so concurrent staff counters never claim the same patient ticket.
