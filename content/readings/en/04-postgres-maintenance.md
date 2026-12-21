A leaderboard changes constantly as players earn points. Its table keeps growing and some queries have become slower. Check how PostgreSQL reclaims space and how the planner estimates rows.

## VACUUM and ANALYZE

**VACUUM** makes space occupied by obsolete row versions reusable once no snapshot needs them. A long-running snapshot can delay cleanup. Check the age of open transactions and whether autovacuum keeps pace with updates.

**ANALYZE** collects statistics used by the query planner. If estimated row counts diverge sharply from actual counts, check when statistics were last updated and whether the data distribution has changed.

## Expand and contract

An **expand-and-contract migration** lets old and new application versions coexist during a rollout. Suppose every new score must record its source.

1. Add a nullable `source` column. Existing processes can still write rows.
2. Deploy writers that fill the column. Keep readers compatible with older rows.
3. Once old writers have stopped, fill missing values in batches. Check for remaining nulls.
4. Enforce the required constraint and remove the temporary handling of missing values.

Before each step, assess the locks needed for schema changes and whether the previous application version can still run if the release is rolled back.
