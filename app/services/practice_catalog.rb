class PracticeCatalog
  REVIEW = ["Reproduction", "Root cause", "Testable AI prompt", "Verdict", "Regression test"].freeze

  DIAGNOSTICS = [
    {
      title: "Databases · Two tickets for seat C12",
      task: <<~TASK,
        A cinema sells reserved seats through four Rails processes sharing PostgreSQL at READ COMMITTED. The bookings table has non-null screening_id, seat_id and status columns. Cancelled rows stay in the table for refunds. A seat can be sold again after cancellation and can be sold independently for a different screening.

        During a presale, two customers received tickets for C12 at the same screening. Both requests opened a transaction, queried for a confirmed booking, found none, inserted a confirmed row and committed. The proposed fix adds FOR UPDATE to the lookup. There is no separate inventory row for a screening and seat.

        Review the fix. Walk through a failing interleaving, propose a database invariant and describe the HTTP response for the losing request. How would you roll this out with existing duplicates and prove the race is fixed?
      TASK
      key: <<~KEY,
        Both reads can finish before either insert. A row lock on an empty result locks no booking. Two different rows can then commit. Enforce at most one confirmed booking per screening and seat with a unique index on (screening_id, seat_id) WHERE status = 'confirmed'. This permits cancellations and later resale.

        Pause conflicting writes during a controlled migration, reconcile duplicate tickets with support, create the index, then resume sales. If writes cannot pause, discuss a coordinated writer guard and concurrent index build. Handle the relevant unique violation outside the failed transaction and return 409. Locking a pre-created inventory row is another viable design with extra storage and lifecycle costs.

        Use two independent connections and a barrier after both reads. Expect one successful sale, one conflict and one confirmed row. Then test cancellation, resale and a second screening.
      KEY
      marks: ["Explains the empty lookup", "Shows both transactions", "Preserves resale and history", "Tests the race"]
    },
    {
      title: "Ruby and Rails · A slow order history page",
      task: <<~TASK,
        A Rails change added the buyer's display name and paid line-item count to each order in GET /orders. The endpoint returns the latest 50 orders in descending created_at and id order. Buyers can be deleted. Some orders contain 20,000 items. Keep the existing response, including orders without buyers or paid items.

        With distinct buyers the SQL log shows 1 query for orders, 50 buyer lookups and 50 COUNT queries. The serializer calls order.buyer&.name and order.items.where(paid: true).count. A teammate suggests adding preload(:buyer, :items). The endpoint has a tight memory budget.

        Explain which queries survive that change. Sketch a bounded-query alternative and state how you would verify the response, latency and allocation cost before accepting the patch.
      TASK
      key: <<~KEY,
        Preloading buyers removes individual buyer lookups. A scoped count still executes SQL for every order. Preloading all items adds an extra query and materializes potentially hundreds of thousands of records.

        Fetch the ordered page with preload(:buyer), then run Item.where(order_id: orders.map(&:id), paid: true).group(:order_id).count. Read counts.fetch(order.id, 0) during serialization. That keeps the original ordering and nil buyers with at most three data queries. A counter cache can reduce read cost but requires correct updates when payment state changes.

        Compare uncached SQL across full renders for 1 and 50 distinct buyers. Include missing buyers, unpaid orders, tied timestamps and one large order. Compare allocated objects and p95 latency on equivalent data.
      KEY
      marks: ["Explains scoped counts", "Shows a bounded query plan", "Accounts for memory", "Verifies full renders"]
    },
    {
      title: "Networking and API · A refund with an unknown outcome",
      task: <<~TASK,
        A mobile app submits POST /refunds for 25 USD against a 100 USD payment. Multiple partial refunds of the same amount are valid. The gateway returns 504 after two seconds. At 2.4 seconds the payment provider logs a successful refund, but the worker exits before saving its response. The app retries five seconds later.

        The provider deduplicates requests carrying the same operation key for 24 hours and supports lookup by merchant reference. The mobile app can be offline for a week. Today each HTTP attempt generates a fresh provider key.

        Design a retry contract across all three parties. Specify what is stored before the first outbound request, how concurrent retries and changed payloads behave, and what the app sees while the outcome is uncertain. Include a recovery test beyond the provider's 24-hour window.
      TASK
      key: <<~KEY,
        A timeout only describes what the caller observed. Give each user intent a persistent client key. Atomically claim it under an authenticated merchant scope, storing a canonical request fingerprint, pending status and stable provider reference before dispatch. A distinct intent gets a fresh key even for an identical amount.

        A concurrent retry returns the existing status resource, for example 202 with a polling URL. Reject changed payment, amount or currency under the same key with 409. Replay the stored outcome on completion. Serialize dispatch and use the same provider key on safe retries.

        Keep local records beyond the client retry horizon. After a crash and a week offline, reconcile by merchant reference before any further refund request. Escalate ambiguous results. Simulate a provider success followed by process death and verify one refund across both attempts.
      KEY
      marks: ["Separates timeout from failure", "Defines retry responses", "Handles key expiry", "Tests crash recovery"]
    },
    {
      title: "Brokers and Data Stores · Duplicate loyalty credits",
      task: <<~TASK,
        A Kafka consumer awards points for settled orders. Each event contains source, event_id, account_id and points. Publishers preserve event_id when republishing. A correction has a new event_id. PostgreSQL stores the account balance and a ledger. The support team can replay a month's events.

        A worker committed a 40-point credit for event E17 at offset 812, then crashed before committing its Kafka offset. A second worker read offset 812 and credited another 40 points. The team proposes setting a Redis key for 24 hours before writing to PostgreSQL.

        Review the proposal. Show how a credit could be lost as well as duplicated. Specify the transaction boundary, deduplication key and offset policy. How would you check correctness after a rebalance and a historical replay?
      TASK
      key: <<~KEY,
        A crash after setting the Redis key can suppress a valid retry. Expiry allows a later duplicate. A Kafka offset identifies a delivery position and can change on republish.

        Use a unique ledger key on (source, event_id). Within one PostgreSQL transaction, insert the ledger entry with ON CONFLICT DO NOTHING RETURNING and apply an atomic balance increment only if the insert succeeded. Verify the payload on conflicts and flag inconsistent reuse. Keep ledger identities through the replay horizon.

        Commit offsets after database success and only through contiguous completed records per partition. Inject crashes before and after the database commit, replay duplicates at new offsets and include a valid correction. Verify one ledger row per event and reconcile totals with the balance.
      KEY
      marks: ["Finds both failure windows", "Defines an atomic write", "Handles replay and offsets", "Reconciles balances"]
    },
    {
      title: "System Design · Checkout during a flash sale",
      task: <<~TASK,
        An online store expects 1,200 checkout requests per second for 90 seconds, then 50 per second. The database handles 400 new orders per second. The payment partner permits 200 authorizations per second. Assume one authorization per accepted order and no retries for the initial estimate.

        Inventory holds expire after two minutes. Customers must see a receipt or a clear rejection within one second. A receipt can mean pending, but every accepted order needs a final outcome before its hold expires. The partner sometimes halves its quota without warning.

        Estimate the backlog if every request enters a queue. Propose an admission policy, the order lifecycle and a response to a quota drop. Explain what you would measure in a load test and which product guarantee needs negotiation during an outage.
      TASK
      key: <<~KEY,
        At 200 authorizations per second, the burst creates 90,000 excess requests. The last request waits roughly 450 seconds at that service rate. Draining the queue with ongoing arrivals takes 600 seconds. The write limit also rules out creating every order immediately.

        Gate admission before reserving inventory. Bound accepted work using observed throughput, oldest hold age and safety margin. Persist a pending order, reservation and outbox record together, return a status URL, then authorize idempotently. Reject excess requests promptly with retry guidance. Reduce admission when quota falls.

        Exercise a 50% quota cut and a full outage. Track response p99, oldest pending age, expiry rate, authorization errors and duplicate charges. Agree how to handle expired holds and late provider success, including reconciliation and voids. A strict final outcome deadline may require rejecting sales while provider state is uncertain.
      KEY
      marks: ["Identifies the bottleneck", "Quantifies queue delay", "Defines admission and expiry", "Tests quota changes"]
    },
    {
      title: "Mock interview · Launch day at a ticketing company · 45 minutes",
      task: <<~TASK,
        You own a Rails ticketing service. A venue releases 3,000 numbered seats at noon. PostgreSQL stores reservations, and a background worker calls an external payment provider. Reservations expire after five minutes. The provider supports idempotent authorization and voids. A customer reports two charges and no ticket.

        0–5 min · Introduce a comparable system you worked on. State what you owned and ask two questions that could change the design.

        5–20 min · Review this worker sequence: read reservation, skip if paid, authorize using a random UUID, update status to paid, enqueue ticket delivery. A trace shows a timeout at 12:04:59, release at 12:05:00 and retry at 12:05:02. Write a review verdict and a regression test plan.

        20–35 min · Design a recovery flow. The seat has already been resold. Explain which writes must be atomic, what the first customer sees, and how support can determine whether a refund is due.

        35–45 min · Describe an incident where your own decision contributed to a problem. Explain how you communicated uncertainty and verified the fix. Finish with two concrete practice goals and a review date.
      TASK
      key: <<~KEY,
        Clarify whether the customer saw authorization holds or captured charges, and whether the provider can look up an operation after a timeout. State which evidence would establish the actual outcome.

        Request changes. A fresh key permits duplicate authorization. A status check before the call cannot protect against expiry during the call. Persist a stable payment intent, reconcile ambiguous outcomes and condition the transition on still owning a valid reservation. Commit ticket intent with the successful state change and make delivery idempotent.

        Preserve the new buyer's allocation. Void obsolete authorizations or refund confirmed captures with tracked compensation. Expose pending resolution and a support reference. Test late success, concurrent expiry, replay and failure after payment persistence. In the incident story, distinguish personal actions from team actions and give an observable outcome.
      KEY
      marks: ["Clarifies assumptions", "Gives a testable review", "Resolves late payments", "Reflects on personal impact"]
    }
  ].freeze

  def self.cards
    cards = {}
    Rails.root.join("docs/plans/behavioral-practice-draft.md").read.scan(/^(\d+)\. \*\*(.+?)\*\* (.+)$/) do |n, title, example|
      marks = case n.to_i
      when 5..15 then ["Context", "My actions", "Outcome", "Lesson learned"]
      when 20..23 then ["Clarifying question", "Options", "Decision", "Verification"]
      else ["Specific details", "Example", "Structure", "Clarity"]
      end
      cards["b-#{n}"] = { title:, key: example, marks: }
    end
    YAML.safe_load_file(Rails.root.join("content/reviews.yml")).each_with_index do |row, i|
      cards["r-#{i+1}"] = row.symbolize_keys.merge(marks: REVIEW)
    end
    DIAGNOSTICS.each_with_index do |card, i|
      cards["d-#{i+1}"] = card.dup
    end
    return cards unless I18n.locale == :ru

    translations = YAML.safe_load_file(Rails.root.join("content/practice.ru.yml"))
    cards.each do |id, card|
      card.merge!(translations.fetch(id).symbolize_keys)
      card[:marks] = russian_marks(id) unless id.start_with?("d-")
    end
  end

  def self.russian_marks(id)
    return ["Воспроизведение", "Первопричина", "Проверяемый запрос к ИИ", "Решение", "Регрессионный тест"] if id.start_with?("r-")

    case id.delete_prefix("b-").to_i
    when 5..15 then ["Контекст", "Мои действия", "Результат", "Вывод"]
    when 20..23 then ["Уточняющий вопрос", "Варианты", "Решение", "Проверка"]
    else ["Конкретика", "Пример", "Структура", "Ясность"]
    end
  end
  private_class_method :russian_marks
end
