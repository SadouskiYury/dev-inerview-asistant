An interviewer asks how PostgreSQL differs from MongoDB, then asks how OLTP differs from OLAP. The first question concerns the **data model**. The second concerns the **workload**. An online store illustrates why these choices are independent.

## Relational and non-relational databases

A **relational database** represents data in tables. Keys link rows, constraints enforce rules and joins retrieve related records. In PostgreSQL, a store might use `orders` and `order_items`. A non-null foreign key ensures every line item belongs to an existing order. A join retrieves an order with all its items.

A **non-relational database** can organize data as documents, key–value pairs or graphs. In MongoDB, a single order document can contain an array of line items. This fits an application that usually reads and changes the whole order at once.

If an application copies a fact across many documents, decide how to keep those copies consistent. Transaction support varies by database. MongoDB supports transactions spanning multiple documents.

## OLTP and OLAP

**Online transaction processing (OLTP)** handles many concurrent, short operations on current data. At checkout, the store checks stock, reserves a quantity and saves the order. The buyer needs a fast response and the store must prevent concurrent purchases from overselling the last unit.

**Online analytical processing (OLAP)** scans and aggregates many records. To compare quarterly revenue by category, a report reads historical orders and returns a small set of totals. Column-oriented storage can help if the report needs only a few columns from each row.

| Decision | OLTP | OLAP |
|---|---|---|
| Goal | Complete one purchase | Compare revenue by category |
| Data touched | A few current rows | Many rows over a time interval |
| What to optimize | Response time and concurrent writes | Scan and aggregation throughput |

PostgreSQL can serve checkout requests and run analytical SQL. MongoDB can serve as the primary OLTP database. If reports slow down checkout, measure resource contention and consider a separate reporting database. First agree on how far its data may lag behind the source.
