PostgreSQL, Kafka and Redis Cluster can all divide data into smaller units and keep copies. To compare them, identify the unit of ownership, the node that accepts writes and the copy a client may read.

## Replication

**Replication** maintains copies of the same data across nodes. Copies can help a service survive a node failure. Some can also serve reads when the caller can tolerate their freshness guarantees.

A tournament service saves a score on the PostgreSQL primary. An asynchronous replica has yet to apply it. The public leaderboard can tolerate a short delay. To show the player their score immediately, read from the primary or wait until the replica reaches the required replication position. See [PostgreSQL high availability](https://www.postgresql.org/docs/18/high-availability.html).

## Partitioning and sharding

**Partitioning** divides data by a key, range or other rule. **Sharding** distributes ownership of those parts across nodes. PostgreSQL can keep monthly partitions on one primary. Kafka distributes a topic's partitions across brokers.

| System | What gets split | What gets copied |
|---|---|---|
| PostgreSQL | Monthly table partitions let a single-month query skip other months. Sharding by tournament_id assigns tournament groups to separate nodes. | A replica applies changes from the primary. An asynchronous replica can lag. |
| Kafka | The producer can use tournament_id to send one tournament's events to a single partition. Ordering applies within a partition. | A partition has a leader and may have followers on other brokers. The replication factor counts all copies, including the leader. |
| Redis Cluster | Each key maps to a hash slot owned by one primary. Slots can move between nodes. | A replica asynchronously copies its primary's keys and can be promoted during failover. |

Read more about [PostgreSQL partitioning](https://www.postgresql.org/docs/18/ddl-partitioning.html), [Kafka design](https://kafka.apache.org/41/design/design/) and [Redis Cluster](https://redis.io/docs/latest/operate/oss_and_stack/reference/cluster-spec/).

## Hot partitions

A **hot partition** receives a disproportionate share of traffic and can limit total throughput. Adding nodes helps only if the work can move across them.

One unusually popular tournament can overload a PostgreSQL shard, increase Kafka consumer lag for one partition and concentrate requests for a leaderboard key on one Redis primary. Splitting work by player group spreads the load. Decide how to combine the partial rankings and whether you still need a single event order for the tournament. See [How Kafka works](18-kafka.md) for consumer parallelism.
