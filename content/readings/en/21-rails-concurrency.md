## Pessimistic and Optimistic Locking

Pessimistic locking acquires a lock before writing. Optimistic locking checks whether the version a writer read is still current.

~~~ruby
stock.with_lock do
  raise OutOfStock if stock.quantity.zero?
  stock.update!(quantity: stock.quantity - 1)
  order.update!(state: "reserved")
end
~~~

Here both records use the same database. The transaction reloads stock under a row lock, so the second checkout checks the quantity after acquiring the lock. Keep remote warehouse calls outside the transaction. A conditional UPDATE can handle simple cases if the caller checks the affected row count. For two operators editing one form, submit the original `lock_version`, handle `ActiveRecord::StaleObjectError` and offer a comparison.

## Constraints and Safe Migrations

A constraint protects every writer, including jobs and direct SQL. Two uniqueness validations can both see an absent record. A unique index allows only one insert. On an idempotency conflict recover the existing outcome.

On large PostgreSQL tables, Rails migrations using `algorithm: :concurrently` require `disable_ddl_transaction!`. Reconcile duplicates and prevent new ones during rollout. [Rails index options](https://api.rubyonrails.org/classes/ActiveRecord/ConnectionAdapters/SchemaStatements.html#method-i-add_index)

## Jobs, Retries, and Checkpoints

Active Job supplies the interface. Delivery depends on the backend. Enqueuing after commit avoids reading uncommitted changes but leaves a crash window before enqueue. Persist important work alongside the business record using a [transactional outbox](10-outbox-and-resilience.md).

Two services request the same export. Use a unique business key and checkpoint data collection, file upload and link delivery separately. If delivery fails, resume there. If a crash occurs between upload and checkpoint, verify the existing file using a stable key. A lease lets another worker take over stalled work. External effects still need replay protection.

## Testing the Behavior

Unit tests check rules, request tests check HTTP contracts, and system tests exercise browser workflows. Race tests need separate connections and real transactions.

## Feature Walkthrough

For an invitation, authorize the caller and commit the invitation together with the intent to email it. Repeated clicks return the existing active invitation. Dispatch after commit and retry temporary failures. A User creation callback would also run on imports and console operations. A service object can coordinate these steps and return an invitation or a rejection reason for the controller to represent over HTTP. Handle unexpected failures separately.

Explain a decision you made, how you tested failure, and how you measured the release. Useful metrics include time to email, queue age and activation rate. Check worker compatibility during schema changes and explain rollback.
