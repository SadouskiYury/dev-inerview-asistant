The order service publishes `OrderCreated`, `PaymentSucceeded` and `OrderCancelled`. The warehouse creates reservations while analytics builds reports. Follow order 42 from the producer to a reservation in PostgreSQL.

## Brokers, Topics, and Partitions

**A broker serves Kafka clients and hosts partition replicas. A topic names a stream of records. A partition is an ordered, append-only log within a topic.**

A record’s position in a partition is its offset. Different brokers can serve partitions of one topic. Each partition has a leader that accepts writes and followers that replicate the log.

Suppose `order.events` has six partitions and replication factor three. That gives six independent logs with three copies of each. **Partitions enable parallelism. Replicas provide redundancy.** Offset 120 in P0 and offset 120 in P1 refer to separate records.

## What the Key Changes

**A partition key is a record field that a producer partitioner can use to choose the target partition.**

With standard key-based routing, a fixed partition count and identical key bytes, events for order 42 land in one log. Kafka orders records **within each partition**. Two producers can still publish business events in the wrong order. Records in different partitions have no global time order.

| Key | What happens |
|---|---|
| `order_id` | Events for one order generally stay together. Different orders can spread across partitions. |
| `tenant_id` | Events for one company generally stay together. A large tenant can overload one partition. |
| No key | The client chooses a partition according to its strategy. Events for a single order may go to different partitions. |

Adding partitions can change the mapping for a key while earlier records stay where they were. Plan the transition if ordering matters. Include an `event_id` and an order version when multiple sources publish concurrently. When processing records concurrently within a partition, check the order of the resulting **effects** too.

## Producer Acknowledgements and Replication

**An acknowledgement tells the producer when the broker considers the write successful.**

With `acks=0` the producer waits for no acknowledgement. With `acks=1` it waits for the leader to append the record. With `acks=all` it waits for the current in-sync replicas (ISR). The `min.insync.replicas` setting gives the minimum ISR size required for that last mode. With replication factor three and minimum two, writes can continue with two synchronized replicas. If only one remains, those writes fail until the ISR recovers.

An idempotent producer prevents duplicate records from supported producer retries. An application can still republish a logical event after a restart. Give it a stable `event_id` and deduplicate on the consumer side. [Kafka Design](https://kafka.apache.org/41/design/design/)

## Consumer Groups, Offsets, and Rebalancing

**A consumer group shares partitions across its members and tracks its own committed offsets.**

The `warehouse` and `analytics` groups consume the stream independently. In a standard consumer group one member owns a partition at a time, and a member can own several. With six partitions and eight consumers subscribed only to that topic in the same group, two consumers are idle.

| Term | What to remember |
|---|---|
| Position | Where a consumer will read next in the current session. |
| Committed offset | Where processing resumes after a restart or ownership change. After processing offset 120, normally commit 121. |
| Rebalance | Redistribution of partitions following membership or assignment changes. The next owner resumes from the committed position. |
| Consumer lag | How far the group position trails the end of the log. Inspect each partition alongside event processing time. |

If offset 122 finishes while 121 is pending, committing 123 can skip 121 after a restart. Commit only past a contiguous range of processed records. Stop or coordinate unfinished work when a partition is revoked. Slow handlers can exceed the allowed interval between polls, triggering repeated rebalances and reducing throughput. Assignment details depend on client policy and protocol version. [Kafka consumer configuration](https://kafka.apache.org/41/configuration/consumer-configs/)

## Delivery Semantics

**Delivery semantics specify which losses or duplicates are possible at a defined boundary.**

| Guarantee | Warehouse example |
|---|---|
| **At-most-once** | Commit the offset before attempting the reservation. A crash between those steps loses the work. |
| **At-least-once** | Commit the reservation before the offset. A crash in between can cause redelivery. Recovery depends on retention, retries and availability. |
| **Exactly-once within Kafka** | A Kafka transaction commits output records and consumed offsets together. Downstream consumers use `read_committed`. External effects have a separate transaction boundary. |

The warehouse can register a unique `event_id` and create the reservation in one PostgreSQL transaction. Advance the offset after that transaction commits. On redelivery, check whether the event was already recorded and skip duplicate work. The handler may run several times while producing **one reservation**. For external HTTP calls, require operation keys at the destination or a way to verify the outcome. [Kafka Design · Message Delivery Semantics](https://kafka.apache.org/41/design/design/#semantics)

## Retries, Ordering, and Replay

**Replay means reading retained records again from an earlier position.**

Retention and topic policy limit what can be replayed. A separate group can rebuild a reporting view. Any handler with side effects must account for operation IDs. A compacted log retains the latest values for keys subject to cleanup rules, making it useful for rebuilding state when full history is unnecessary.

If processing `PaymentSucceeded` temporarily fails, waiting on its partition maintains order but delays later records. A retry topic lets processing continue, so `OrderCancelled` might run before the retried payment. Validate order versions and permitted state transitions. For an unrecoverable message, store the failure reason and original topic, partition and offset so an operator can replay it after fixing the issue.
