Two customers try to buy the last item at the same time. To explain what happens, trace which row each transaction reads, where it waits and how the database decides which changes can commit.

## ACID

A **transaction** groups operations into one unit of work. `COMMIT` makes the changes permanent and `ROLLBACK` discards them. Consider an order and a stock deduction within the same transaction.

| Property | Meaning | Checkout example |
|---|---|---|
| Atomicity | All changes commit together or none do. | If creating the order fails, the stock deduction rolls back. |
| Consistency | A correctly written transaction preserves the rules that keep data valid. | A constraint prevents negative stock. |
| Isolation | The isolation level controls how concurrent transactions observe and affect one another. | The second buyer may see a different quantity depending on when the query runs. |
| Durability | Committed changes survive failures covered by the configured guarantees. | With standard durability settings, the order survives a normal database restart. |

## MVCC and snapshots

**Multi-version concurrency control (MVCC)** keeps several versions of a row. A snapshot determines which versions a query can see. Each transaction also sees its own earlier changes.

Suppose two units are in stock. Transaction A adds one but has yet to commit. A sees three. A plain `SELECT` in B sees the previous quantity of two without waiting for A's row lock. If B tries to write to the same row, it may need to wait.

## Isolation levels

Keep B in a single transaction throughout this example.

| Step | Transaction A | Transaction B |
|---|---|---|
| 1 | Changes the quantity from 2 to 3. | |
| 2 | | Reads 2 with a plain SELECT. |
| 3 | Commits. | |
| 4 | | Repeats the SELECT. |

| PostgreSQL level | Second read | Explanation |
|---|---|---|
| Read Uncommitted | 3 | PostgreSQL treats this as Read Committed and never exposes another transaction's uncommitted changes. |
| Read Committed (default) | 3 | Each statement takes a fresh snapshot. The second query begins after A commits. |
| Repeatable Read | 2 | Both queries share the snapshot established by B's first query. |
| Serializable | 2 | Both reads use the same snapshot. The outcome fits a serial execution of B followed by A, so both can commit. |

If B now tries to update that row at Repeatable Read, PostgreSQL detects A's committed change since B's snapshot and raises a serialization failure. Roll back and **retry the whole transaction**. The decision to write may have relied on the earlier quantity. See [PostgreSQL transaction isolation](https://www.postgresql.org/docs/18/transaction-iso.html).

## Read anomalies

- **Dirty read.** B sees 3 before A commits, then A rolls back to 2. PostgreSQL prevents this at every isolation level.
- **Non-repeatable read.** B reads the same row twice and sees 2 followed by 3 after A commits. This is possible at Read Committed.
- **Phantom read.** B repeats a search for pending orders and finds an extra order inserted and committed by A. This is possible at Read Committed. PostgreSQL's Repeatable Read prevents phantoms.

## Write skew

Two pickup sites each hold one spare unit. The store requires at least one unit in reserve across both sites. At Repeatable Read, A and B each see a total of two. A removes the spare from one site and B removes the spare from the other. The writes touch different rows, so both can commit and leave zero units.

This is **write skew**. Both transactions checked a shared rule and together violated it. If both run at [Serializable](https://www.postgresql.org/docs/18/transaction-iso.html#XACT-SERIALIZABLE), PostgreSQL aborts one. The retry must check the total again.

## Row locks and concurrent writes

A row lock prevents conflicting changes or incompatible locks on that row. PostgreSQL normally holds it until the transaction ends. Ordinary reads continue through MVCC.

With one unit left, two buyers could each read 1, calculate 0 in application code and write 0. Both orders could succeed even though only one deduction took effect. This **lost update** has two common remedies at Read Committed.

- **Read under lock.** A acquires `SELECT … FOR UPDATE`, checks for stock, creates the order and sets the quantity to 0. B waits and then reads 0 after A commits.
- **Conditional update.** Run the statement below. A competing update waits and rechecks the condition against the latest committed row. If zero rows change, decline the purchase. Commit the order and deduction together.

~~~sql
UPDATE stock
SET quantity = quantity - 1
WHERE id = 42 AND quantity > 0;
~~~

`FOR UPDATE` locks rows that exist. An empty lookup leaves a future insert unprotected. Use a unique constraint for competing inserts and a separate [idempotency key](08-http-idempotency.md) for a payment retry.

## Lock waits and deadlocks

A holds a lock on product 42 and waits for 43. B holds 43 and waits for 42. PostgreSQL detects this cycle and aborts one transaction. Retry the entire transaction if appropriate. Acquiring product locks in ascending ID order prevents this particular [deadlock](https://www.postgresql.org/docs/18/explicit-locking.html#LOCKING-DEADLOCKS).

| Lock policy | Behavior | Suitable request |
|---|---|---|
| Default | Wait for the lock to become available. | The buyer needs product 42 and can wait. |
| NOWAIT | Fail immediately on conflict. | The buyer needs product 42 and wants an immediate response. |
| SKIP LOCKED | Skip unavailable rows. | A queue worker can take job 2 while job 1 is busy. |

A plain `SELECT` also acquires an `ACCESS SHARE` table lock. DDL requiring `ACCESS EXCLUSIVE` can therefore delay reads. Weaker row lock modes such as `FOR NO KEY UPDATE` and `FOR KEY SHARE` allow some operations to proceed together. Consult the [lock compatibility tables](https://www.postgresql.org/docs/18/explicit-locking.html).

In Rails, use `with_lock` to protect a read followed by a write. For two users editing the same form, consider `lock_version` to detect stale submissions. See [Reliable Rails workflows](21-rails-concurrency.md).
