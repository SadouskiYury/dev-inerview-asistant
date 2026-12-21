## Requirements and Invariants

An invariant is a rule that must hold in every applicable state. Distinguish an accepted order from a confirmed order. Clarify peak load, latency targets, acceptable catalog lag, ownership of changes and the response to an unknown payment outcome.

A customer buys the last item. Confirm only after payment and reservation succeed. Retries must produce one charge. The catalog can show stale stock, but checkout must consult the authoritative source.

## A Walk-through

1. **API.** Send a POST with a stable [idempotency key](08-http-idempotency.md) for one payment intent.
2. **Local consistency.** Commit local state and the next action together. Protect stock and operation identity with [transactions and locks](01-locking-and-idempotency.md).
3. **Delivery.** Publish by order ID through an [outbox](10-outbox-and-resilience.md). Guard the local effect against [Kafka](18-kafka.md) redelivery.
4. **Failure.** A confirmed charge followed by a warehouse rejection requires a tracked refund. Resolve ambiguous warehouse timeouts before compensating. See [Saga and 2PC](07-saga-and-2pc.md).
5. **Customer view.** Expose a pending order while waiting for confirmation. Explain [consistency trade-offs](06-cap-acid-base.md).
6. **Operations.** Measure payment-to-confirmation delay, oldest outbox age, partition lag, pending refunds and [ledger](13-payment-ledger.md) discrepancies.

## Design Patterns and Cost

An adapter translates provider APIs. A strategy makes a fee algorithm replaceable. Use SOLID and KISS to assess the cost of future changes.

Reconciling N provider operations with M local entries by repeated array searches can take O(N × M) time. Indexing local IDs in a hash takes O(M) extra space and brings expected total time to O(N + M). Compare batching or database joins for large inputs. In a design interview, trace each durable write, what can repeat and the identifier used to recover the outcome.
