## Transactional Outbox

**Store a message to publish in the same local transaction as the business change.**

Once the transaction commits, a relay can publish the pending message. The relay marks the row as sent only after the broker acknowledges it. The consumer records the event ID in the same transaction as its local changes.

**Example.** An order and its outbox row commit together. The relay publishes the event and crashes before updating the row. When it retries, the warehouse recognizes the event ID and skips the second reservation.

## Deadlines and retries

**A deadline bounds total work. Retry backoff adds delays, and jitter spreads attempts across clients.**

Set one time budget for all attempts. Increase the delay between retries and randomize it so clients recovering from a shared outage do not all retry at once. Retry transient errors only when repeating the operation is safe.

**Example.** With three layers making three attempts each, one request can produce 27 calls to the warehouse. Give one layer responsibility for retries. Limit the attempts and check the remaining time before each call.

## Circuit breaker

**A circuit breaker stops calls to a failing dependency and later probes for recovery.**

An open breaker rejects calls immediately. A half-open breaker allows a limited number of probes. Decide what useful response the application can still provide while the breaker is open.

**Example.** During a warehouse outage, the catalog could show the last known availability with a timestamp. Checkout could retain an order in a pending state if customers understand that inventory has yet to be reserved.

## Rate limiting

**Rate limiting caps traffic over time. Token bucket permits bursts, leaky bucket smooths them, and a sliding window counts recent requests.**

A token bucket accumulates unused capacity up to a limit. A queue-based leaky bucket releases work at a steady rate. A sliding window tracks usage over the most recent interval.

**Example.** A partner gets five tokens per second with capacity for 20. After an idle period, it can send 20 requests immediately. Add a separate concurrency limit so slow calls cannot occupy every worker.
