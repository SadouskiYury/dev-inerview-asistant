## Redis Data Structures

Redis stores data in memory with configurable persistence. Use a String for a counter, a Hash for related fields and a Sorted Set for ranking. Pub/Sub reaches online subscribers. Streams retain records and support consumer group positions and acknowledgments.

For a tournament top ten, use a Sorted Set if PostgreSQL can rebuild the ranking. TTL sets key lifetime. Eviction frees memory under pressure. Evaluate RDB snapshots, AOF logging and replica lag separately when planning recovery.

## Atomicity and Distributed Leases

A lease grants temporary ownership. Acquire with `SET key token NX PX ttl` and release with an atomic ownership check. MULTI/EXEC runs queued commands without other clients interleaving, but execution errors do not roll back neighboring commands. Pipelining saves round trips.

Worker A stalls past expiry. B acquires a new lease and writes its result. When A resumes, it can overwrite B unless the receiver rejects stale versions or fencing tokens. Redlock has timing and failure assumptions. For a PostgreSQL invariant, first consider a database constraint or atomic write.

[Redis locks](https://redis.io/docs/latest/develop/clients/patterns/distributed-locks/) · [Redis transactions](https://redis.io/docs/latest/develop/using-commands/transactions/)

## Elasticsearch as a Search Projection

Mappings describe indexed documents. A text field supports analyzed word search, and keyword supports exact values and aggregations. Primary shards partition an index. Replicas copy shards. Search visibility after refresh and write durability are separate guarantees.

After a product rename in PostgreSQL, events or change data capture update the index. Reject older versions that arrive late. To rebuild, populate a new index, catch up on changes, then switch the alias. Read authoritative data at checkout whenever freshness is mandatory.

[Near real-time search](https://www.elastic.co/guide/en/elasticsearch/reference/8.19/near-real-time.html)
