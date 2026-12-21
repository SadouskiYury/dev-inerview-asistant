# Reliable Event Delivery

## Transactional Outbox

**Store a message to publish in the same local transaction as the business change.**

Бизнес-запись и поручение на отправку фиксируются вместе. Relay публикует и помечает запись после подтверждения. Получатель фиксирует event_id вместе с локальным эффектом.

**Пример.** Заказ записан вместе с outbox. Relay отправил событие и упал до отметки. Повторный event_id не создаст второго резерва, если склад атомарно сохранит ID и резерв.

## Deadlines and retries

**A deadline bounds total work. Retry backoff adds delays, and jitter spreads attempts across clients.**

Общий бюджет ограничивает все попытки. Backoff увеличивает паузу, jitter распределяет запросы во времени. Повторяют временный сбой при безопасном повторном эффекте.

**Пример.** Три слоя по три попытки дают до 27 вызовов склада. Оставь повторы на одном слое с лимитом попыток, паузами и общим deadline.

## Circuit breaker

**A circuit breaker stops calls to a failing dependency and later probes for recovery.**

Open быстро отклоняет вызов, half-open пропускает пробу. Graceful degradation определяет полезное поведение при отказе.

**Пример.** При сбое склада каталог покажет последнее известное наличие, а checkout сохранит заказ в ожидании резерва, если это поддерживает продукт.

## Rate limiting

**Rate limiting caps traffic over time. Token bucket permits bursts, leaky bucket smooths them, and a sliding window counts recent requests.**

Лимитер ограничивает частоту. Token bucket допускает накопленный всплеск, leaky bucket в варианте очереди выпускает работу равномерно, sliding window считает обращения за подвижное окно.

**Пример.** Партнёру выделили 5 токенов в секунду и ёмкость 20. После простоя он может отправить 20 запросов сразу. Для зависших запросов нужен отдельный предел параллелизма.

## Knowledge Check

Relay отправил сообщение, получил подтверждение и упал до отметки. Что увидит получатель?

<details><summary>Answer and Explanation</summary>

Сообщение может прийти повторно. Сохрани ID вместе с локальным эффектом, чтобы повтор не создал второй резерв.

</details>

[Next: Payment Ledger and Reconciliation](13-payment-ledger.md)
