In this Rails application a user can publish many posts and hold a different role in each team. Follow the queries behind those associations, the objects Rails loads and the invariants the database enforces.

## Relations and Scopes

**An Active Record relation describes a query that can be composed before it is executed.**

You can chain filters, ordering and limits before loading records. A scope gives a reusable query fragment a name.

~~~ruby
recent = Post.where(published: true).order(created_at: :desc)
recent.limit(20).to_a # Run the query and instantiate models.
~~~

`where` returns a relation. `find(id)` looks up a primary key and raises `ActiveRecord::RecordNotFound` if it is missing. `find_by` returns one match or `nil`. Specify an order whenever the choice between matching rows matters.

## Joins and Eager Loading

**A join combines rows for filtering or projection. Eager loading retrieves associated records before the application accesses them.**

An **N+1** occurs when a first query fetches a list and iterating over it issues another query for each unloaded association.

~~~ruby
Post.limit(20).preload(:author).each { |post| puts post.author.name }
~~~

Expect two queries in the usual case, one for posts and one for the collected author IDs. With 20 distinct authors, lazy loading could issue 21 queries. Compare SQL logs including the rendering step.

| Method | When it helps |
|---|---|
| `joins(:author)` | Filter posts by author. The join alone leaves the association cache empty. |
| `left_joins(:posts)` | Include users who have no posts. |
| `preload(:author)` | Load authors in a separate query. |
| `eager_load(:posts)` | Load via LEFT OUTER JOIN. A has-many association can multiply SQL rows. |
| `includes(:posts)` | Ask Rails to load posts. The query determines whether Rails uses separate queries or a join. |

Suppose you need users who have published posts and want to display **all** their posts. Separate filtering and loading with `User.joins(:posts).where(posts: { published: true }).distinct.preload(:posts)`. Two matching posts produce two joined rows, so use `distinct` to return the user once. The preload then retrieves the complete collection. [Rails · Active Record Query Interface](https://guides.rubyonrails.org/active_record_querying.html)

## Projection, Aggregation, and Batching

**Projection selects needed columns, aggregation summarizes rows, and batching bounds the number processed at once.**

Pick a result shape based on what the caller needs. Model methods, scalar output and large background updates each suit different queries.

| Method | Result |
|---|---|
| `User.select(:id, :email)` | A relation loading only selected model attributes. Reading an omitted attribute can raise an error. |
| `User.pluck(:id)` | An array of values without instantiating models on a typical unloaded relation. |
| `User.order(:id).pick(:email)` | One value from the first row or nil. |
| `User.where(active: true).exists?` | A boolean indicating whether a match exists. |
| `User.find_each` | Load batches and yield individual models to application code. |
| `User.in_batches` | Yield a relation per batch for bulk SQL operations. |

Count posts per user with `User.left_joins(:posts).group("users.id").count("posts.id")`. This produces a hash keyed by user ID, with zero for users who have no posts. A bulk update such as `User.where(active: false).in_batches.update_all(review_needed: true)` skips normal model validations, callbacks and automatic timestamp updates. When these behaviors matter, process models in batches and account for the extra work.

## Association Modeling

**A join model represents a relationship as a record. A polymorphic association can reference different model types. Single-table inheritance stores a class hierarchy in one table.**

Give a relationship its own model when it carries additional data. Polymorphism identifies the type of the associated record. STI identifies the subtype of a record in the current table.

- **Join model.** A user’s role depends on their team. Model `Membership` with `user_id`, `team_id` and `role` for `has_many :through`. A unique user and team pair prevents duplicate memberships when the business permits only one.
- **Polymorphic association.** Comments on posts and tasks store `commentable_type` and `commentable_id`. A conventional foreign key cannot reference several target tables. Consider separate relationships if database integrity is critical.
- **STI.** Email and SMS notifications share a lifecycle and table. The `type` column selects the Ruby subclass. Consider separate tables if each subtype needs many different required fields.

## Association Lifecycle

**Association lifecycle rules determine what happens to related records when a parent is deleted.**

A draft order can be deleted with its line items. Paid orders may need to stay available for historical reporting. Choose the rule that preserves the required records.

- `dependent: :destroy` destroys associated objects and runs their callbacks.
- `dependent: :delete_all` deletes related rows directly and skips their callbacks.
- `dependent: :nullify` clears the foreign key when the column allows NULL.
- Restriction prevents deletion while associated records exist. A database constraint can preserve this invariant across other clients.

[Rails · Association Basics](https://guides.rubyonrails.org/association_basics.html)
