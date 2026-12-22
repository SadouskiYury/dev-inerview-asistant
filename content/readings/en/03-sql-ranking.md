A store keeps orders and line items in separate tables. To design the relationship and query the order list, start by defining what one row in each table represents.

## Tables and relationships

| Table | Columns | One row per |
|---|---|---|
| orders | id, status, created_at | Order |
| order_items | id, order_id, product_id, quantity, unit_price_cents | Line item |
| products | id, name | Catalog product |

One order can contain many items. Each item belongs to a single order. Orders and products have a many-to-many relationship through `order_items`. Quantity and purchase price describe that relationship.

## Primary and foreign keys

A **primary key** uniquely identifies a row. A **foreign key** requires each non-null value to reference an existing key. Add `NOT NULL` to make the reference mandatory.

Two items in order 42 share `order_id = 42` and have different item IDs. The database rejects an item referencing order 99 if that order does not exist. Decide what deletion means for the business. You might prevent deletion while items exist or allow a draft and its items to be removed together.

## Constraints

Database constraints protect data regardless of which client writes it.

| Constraint | Rule for a line item |
|---|---|
| NOT NULL | Both order_id and quantity must be present. |
| FOREIGN KEY | The order must exist. |
| CHECK | Quantity must be positive. |
| UNIQUE | Enforce a unique (order_id, product_id) pair if the store allows only one line per product in each order. |

Two concurrent application checks can both report that no matching line exists. The unique constraint prevents both inserts from committing. Use both `NOT NULL` and `CHECK (quantity > 0)` because a check alone permits a null quantity.

## Normalization

**Normalization** groups attributes by their dependencies to reduce duplication and update anomalies. The current price belongs to the catalog product. The price paid belongs to the order item. If the catalog price rises from 100 to 120, the paid order must still show 100. Its `unit_price_cents` records a distinct historical fact.

- **First normal form** removes repeating groups such as product_1 and product_2.
- **Second normal form** requires each non-key attribute to depend on the whole candidate key. A product name depends only on the product ID and belongs in the product table.
- **Third normal form** addresses dependencies through other attributes. If an order determines the customer and the customer determines their current email, store that email with the customer.

## Joins and aggregation

An inner join returns matching pairs. A left join keeps every row from the left side, including rows without a match. To list all orders and count their items, including empty drafts, use the following query.

~~~sql
SELECT o.id, COUNT(i.id) AS item_count
FROM orders AS o
LEFT JOIN order_items AS i ON i.order_id = o.id
GROUP BY o.id;
~~~

`COUNT(i.id)` ignores nulls, giving an empty draft a count of zero. `COUNT(*)` would count the row preserved by the left join and return one. To count only qualifying items and keep empty orders, place the item filter in `ON`. To keep orders with at least two items, add `HAVING COUNT(i.id) >= 2` after grouping.

## Window functions and CTEs

A **window function** computes a value across related rows while preserving each row. A common table expression (CTE) names an intermediate result using `WITH`.

To find the most expensive items in each order, calculate `RANK() OVER (PARTITION BY order_id ORDER BY unit_price_cents DESC)` inside a CTE. Prices of 120, 120 and 80 receive ranks 1, 1 and 3. Filter the result to rank 1 to return both winners. For exactly one result per order, use `ROW_NUMBER()` with a unique tie-breaker such as the item ID.
