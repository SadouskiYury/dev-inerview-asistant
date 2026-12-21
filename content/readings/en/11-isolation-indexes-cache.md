See [transaction isolation](01-locking-and-idempotency.md) and [index selection](02-indexes-explain.md) for the database side of the problem.

## Cache-aside, write-through and write-behind

**Cache-aside loads on a miss. Write-through writes through to storage synchronously. Write-behind persists changes asynchronously.**

With cache-aside the application controls when to populate the cache. With write-through the caching layer updates the underlying store before acknowledging a write. With write-behind an acknowledged write may still be waiting for persistence.

**Example.** A reader fetches a price of 100. A writer changes it to 120 and invalidates the key. The reader then stores 100 under that same key. A versioned key keeps the stale write separate if readers can reliably discover the current version.

## Cache stampede

**A cache stampede occurs when many requests rebuild the same expired hot entry.**

Coalesce concurrent requests for the same key into one database lookup. If the freshness contract allows it, serve an older value while a worker refreshes it. Randomizing expiration times helps when many different keys would otherwise expire together.

**Example.** One request refreshes the price of a popular item. Other requests may show the previous price only while its age stays within the agreed limit.
