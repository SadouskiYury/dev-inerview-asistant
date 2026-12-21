# Designing a Checkout System

## Requirements and Invariants

**An invariant is a rule that must hold throughout the states where it applies.**

Инвариант — правило, которое система обязана сохранять. Для checkout уточни, что означает «заказ принят» и «заказ подтверждён», какой ответ допустим при неизвестном результате и сколько времени может отставать каталог.

Кейс: покупатель платит за последнюю штуку. Заказ подтверждаем после оплаты и резерва. При повторе запроса платёж проводится один раз. В каталоге допустим старый остаток, при подтверждении покупки проверяем авторитетный источник. Уточни нагрузку и пики, ожидаемую задержку и владельца каждого изменения.

## A Walk-through

1. **API.** Клиент отправляет POST со стабильным ключом одной попытки оплаты. Подробно — [Idempotency-Key](08-http-idempotency.md).
2. **Local consistency.** Сервис фиксирует локальное состояние и поручение для следующего шага. БД защищает остаток и уникальность операции. См. [Transactions and Locks](01-locking-and-idempotency.md).
3. **Delivery.** Relay публикует событие по `order_id`. Потребитель защищает локальный эффект от повтора. См. [Outbox](10-outbox-and-resilience.md) и [Kafka](18-kafka.md).
4. **Failure.** Провайдер подтвердил списание, склад отказал. Saga инициирует возврат и хранит его статус до подтверждения. Timeout склада требует сначала разрешить неизвестный исход. См. [Saga and 2PC](07-saga-and-2pc.md).
5. **Customer view.** Каталог может временно отставать. Заказ остаётся в явно обозначенном промежуточном состоянии. См. [CAP, ACID, and BASE](06-cap-acid-base.md).
6. **Operations.** Следим за временем от оплаты до подтверждения заказа, возрастом outbox, lag по партициям, незавершёнными возвратами и расхождениями сверки. См. [Ledger](13-payment-ledger.md).

## Design Patterns and Cost

**An adapter translates an external interface. A strategy makes an algorithm interchangeable. Big O describes how a specified cost grows with input size.**

Adapter скрывает различия API провайдеров, Strategy позволяет заменить, например, алгоритм комиссии. SOLID и KISS помогают оценивать стоимость изменения. Для задач с коллекциями называй вход и измеряемый ресурс.

Рассмотрим сверку N провайдерских и M локальных операций. Для повторного поиска по массиву по каждой операции стоимость может вырасти до O(N×M). Индекс по ID в Hash даёт ожидаемое O(N+M) времени и O(M) дополнительной памяти. Для большого объёма данных сравни это с батчами или соединением в БД.

## Interview Question

*How would you design a checkout flow that tolerates retries, broker redelivery, and a warehouse timeout without charging a customer twice? Walk through the point where each operation becomes durable.*

<details><summary>Answer Outline</summary>

Начни с гарантий и сценария успеха. Затем для каждого сбоя укажи, что уже зафиксировано, что может повториться и по какому ID восстанавливается результат. Заверши trade-off и метрикой, по которой заметишь нарушение гарантии.

</details>

[Next: Algorithms and Big O](17-fundamentals.md)
