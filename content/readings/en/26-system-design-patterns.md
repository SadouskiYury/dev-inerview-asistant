Checkout depends on a slow payment provider, a warehouse that sometimes times out and a storefront updated through a broker. For each pattern, name a concrete failure, an acceptable outcome and the cost of the solution.

## Resilience Patterns

| Pattern | Application |
| --- | --- |
| Timeout and deadline | Limit each wait and keep the whole operation within a shared time budget. |
| Retry and exponential backoff with jitter | Retry transient failures only when safe. Increase delays and randomize them to prevent synchronized retries. |
| Circuit breaker | In the closed state, count failures. Open to stop calls, then allow limited half-open probes before recovery. |
| Rate limiting | A token bucket permits short bursts while controlling the sustained rate. |
| Bulkhead | Separate payment and catalog pools so a slow provider cannot consume every connection. |
| Backpressure and load shedding | Slow producers when queues grow and reject work beyond usable capacity. |
| Graceful degradation | Keep browsing available even if payment fails. Never report an unconfirmed charge as successful. |

Choose one retry layer. Three layers making three attempts each can turn a single operation into 27 calls. Select timeouts from observed latency, cap concurrency and monitor timeout percentage, retry rate, breaker transitions and queue depth.

[AWS guidance on timeouts, retries and jitter](https://aws.amazon.com/builders-library/timeouts-retries-and-backoff-with-jitter/)

## Messaging and Workflow Patterns

| Pattern | Application |
| --- | --- |
| Transactional outbox | Save the order and publication intent in one local transaction. A relay can deliver more than once. |
| Inbox and idempotent consumer | Store message identity with the local effect so replay cannot repeat it. |
| Saga | Coordinate local commits and compensate when later steps fail. Track a refund after a warehouse rejection. |
| Dead-letter queue | Isolate messages after retries run out. Diagnose them and define safe replay. |
| CQRS | Protect checkout invariants on writes while serving a separate read model with a known lag budget. |
| Event sourcing | Rebuild order state from an authoritative event history. Budget for schema evolution and replay. |
| Cache-aside | Look up a product in Redis, load from the database on a miss and repopulate the cache. Plan invalidation. |

## Architecture and Code Patterns

| Pattern | Where it helps |
| --- | --- |
| Adapter and anti-corruption layer | Translate two providers’ external status formats and meanings into a local payment model. |
| Strategy and factory | Choose a fee algorithm through a common interface. Use a factory to construct the required implementation. |
| Decorator and facade | Wrap a client to record metrics. Simplify a complex subsystem behind a facade. |
| Observer and publish–subscribe | Notify subscribers of changes. Across services, address delivery, ordering and duplicates. |
| Strangler Fig | Route one endpoint at a time to a replacement, compare outcomes and retain a way back. |
| Service discovery and API gateway | Locate service instances and route external requests through shared access controls. |

[Azure architecture pattern catalog](https://learn.microsoft.com/en-us/azure/architecture/patterns/)
