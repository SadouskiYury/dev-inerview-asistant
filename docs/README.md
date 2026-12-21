# Senior Ruby Backend · маршрут подготовки

[Локальное учебное приложение](APP.md) · [План развития](roadmap.md) — все уроки, самопроверка и прогресс.

Учебные карточки лежат в `sessions/`. Каждая начинается с английского определения, затем даёт русский перевод и один пример.

## Databases

1. [Database Fundamentals](sessions/00-databases-overview.md)
2. [Relational Data Modeling](sessions/03-sql-ranking.md)
3. [How Transactions Interact](sessions/01-locking-and-idempotency.md)
4. [Indexes and EXPLAIN](sessions/02-indexes-explain.md)
5. [Maintaining PostgreSQL](sessions/04-postgres-maintenance.md)

## Ruby and Rails

1. [Ruby Collections and Enumerable](sessions/19-ruby-collections.md)
2. [Inside Ruby](sessions/14-ruby-runtime.md)
3. [Concurrency in Ruby](sessions/25-ruby-concurrency.md)
4. [Inside a Rails Request](sessions/20-rails-request-and-mvc.md)
5. [Active Record](sessions/15-rails-core.md)
6. [Reliable Rails Workflows](sessions/21-rails-concurrency.md)
7. [Authorization in Rails](sessions/12-authorization.md)

## Networking and API

1. [Networking: From URL to Rails](sessions/22-networking.md)
2. [HTTP Methods and Idempotency](sessions/08-http-idempotency.md)
3. [API Contracts and Pagination](sessions/09-api-contracts.md)

## Brokers and Data Stores

1. [Choosing a Message Broker](sessions/16-brokers-and-stores.md)
2. [How Kafka Works](sessions/18-kafka.md)
3. [Redis and Elasticsearch](sessions/24-redis-and-search.md)
4. [Cache Patterns and Invalidation](sessions/11-isolation-indexes-cache.md)

## System Design

1. [Scaling Distributed Systems](sessions/05-postgres-scaling.md)
2. [Consistency Under Failure](sessions/06-cap-acid-base.md)
3. [Saga and Two-Phase Commit](sessions/07-saga-and-2pc.md)
4. [Reliable Event Delivery](sessions/10-outbox-and-resilience.md)
5. [Payment Ledger and Reconciliation](sessions/13-payment-ledger.md)
6. [Designing for Failure](sessions/26-system-design-patterns.md)
7. [Designing a Checkout System](sessions/23-system-design.md)
8. [Algorithms and Big O](sessions/17-fundamentals.md)

[Behavioral interview practice](plans/behavioral-practice-draft.md)

## Формат вопроса

- **Core question** — базовая проверка понимания.
- **Follow-ups / tricky questions** — вложенные уточнения, которыми интервьюер проверяет глубину.
- **Practice** — короткая задача или разбор кейса.

Для базовых понятий сначала даём короткое определение на английском, которое можно произнести на интервью. Под ним пишем русский перевод и при необходимости добавляем пример. В вопросах и объяснениях сохраняем принятые английские термины.
