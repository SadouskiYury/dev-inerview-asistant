A leaderboard for tournament 42 shows the top ten of 80,000 players. The page used to load in 100 ms. Now it sometimes takes ten seconds. Check a trace or the query log first. If SQL accounts for only a few milliseconds, inspect connection pool waits and Rails processing. In this example the query itself is slow.

## The leaderboard query

Each row holds one player's score in one tournament. A smaller player ID wins a tie, which makes the order deterministic.

~~~sql
SELECT player_id, score
FROM scores
WHERE tournament_id = 42
ORDER BY score DESC, player_id ASC
LIMIT 10;
~~~

## B-tree and composite indexes

A **B-tree** supports equality, range searches and ordered scans. A composite index orders entries by its first key and uses subsequent keys to break ties.

The existing index on `(tournament_id)` locates participants but leaves them in an arbitrary score order. An index on `(tournament_id, score DESC, player_id ASC)` groups participants by tournament and sorts each group in leaderboard order. With a fixed tournament ID the scan can stop after ten qualifying rows. See [Indexes and ORDER BY](https://www.postgresql.org/docs/18/indexes-ordering.html).

## EXPLAIN and EXPLAIN ANALYZE

`EXPLAIN` shows the planner's chosen operations and row estimates. `EXPLAIN ANALYZE` **executes the statement**, including any writes, and adds actual measurements. Use `BUFFERS` to compare page accesses. Where a node has multiple loops, its actual row count is the average per loop.

Read these illustrative [plan fragments](https://www.postgresql.org/docs/18/using-explain.html) from the child upwards. The child's output becomes the parent's input.

## Before the composite index

~~~text
Limit                              (actual rows=10 loops=1)
  -> Sort                          (actual rows=10 loops=1)
       Sort Key: score DESC, player_id
       Sort Method: top-N heapsort
       -> Bitmap Heap Scan on scores  (actual rows=80000 loops=1)
            Recheck Cond: tournament_id = 42
            -> Bitmap Index Scan on scores_tournament_idx
                 Index Cond: tournament_id = 42
~~~

The bitmap index scan locates the candidates. The heap scan fetches **80,000 rows** and passes them to the sort. A top-N heapsort keeps only the best candidates in memory but still examines every input row. The ten rows shown for Sort and Limit are their outputs.

## After the composite index

~~~text
Limit                              (actual rows=10 loops=1)
  -> Index Scan using scores_leaderboard_idx on scores
                                   (actual rows=10 loops=1)
       Index Cond: tournament_id = 42
~~~

The index scan starts at the right tournament and produces rows in the requested order. Limit stops it after ten rows. No separate sort remains. To understand memory and disk activity, inspect buffer counts and timing alongside the number of rows returned.

## Trade-offs

The planner chooses by estimated cost. A sequential scan can be cheaper for a query touching most of the table. The new index consumes space and adds work to inserts and score changes. Compare plans for tournaments of different sizes, page latency at comparable load and the cost of updating scores.

## Choosing an index type

Match the index to the operators and access pattern. The leaderboard needs B-tree ordering. GIN with a suitable operator class often fits array membership, JSONB and full-text searches. GiST can help find overlapping booking intervals. Hash indexes support equality only. For a predicate on `lower(email)`, compare plans with an index on that expression. See [PostgreSQL index types](https://www.postgresql.org/docs/18/indexes-types.html).
