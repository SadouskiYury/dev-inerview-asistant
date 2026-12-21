A store serves external partners, a shipping service and a mobile app. The best interface for each depends on how clients request data and how their contracts evolve.

## REST, gRPC and GraphQL

| Interface | Contract | Example |
|---|---|---|
| REST | A uniform interface exposes resources. | A partner retrieves an order over HTTP. |
| gRPC | A typed service definition describes remote calls and supports streaming. | A shipping service returns delivery rates. |
| GraphQL | Clients select fields from a typed schema. | A mobile screen requests a subset of order and shipment fields. |

With GraphQL, enforce permissions when resolving fields, limit the cost of nested queries and check for N+1 database queries when loading related records.

## Backward compatibility

A **backward-compatible change** preserves behavior existing clients rely on. If `amount` has always meant cents, changing its unit can break calculations even when the data type stays the same. Keep its meaning and add a documented `amount_minor` field. If a breaking change is essential, introduce a new version through the URI or media type.

## Keyset pagination

Large offsets require the database to pass over skipped rows. **Keyset pagination** starts after the last ordering key returned. For orders sorted newest first, two records can share a timestamp. Use a unique ID to break ties and carry both values in the cursor.

~~~sql
SELECT id, created_at
FROM orders
WHERE (created_at, id) < ($1, $2)
ORDER BY created_at DESC, id DESC
LIMIT 20;
~~~

Use the last row's timestamp and ID as the next page's parameters. Associate the cursor with the same filters and sort direction. A cursor gives a position in the ordering. It provides no snapshot across requests, so rows whose sort keys change can move between pages.
