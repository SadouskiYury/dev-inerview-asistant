# Saga and Two-Phase Commit

## Saga

**A saga coordinates local transactions and uses compensating actions when a later step fails.**

Saga связывает локальные транзакции и компенсирует уже зафиксированные шаги при окончательном отказе. При orchestration следующий шаг выбирает координатор. При choreography участники реагируют на события.

**Пример.** Провайдер списал €80, склад подтвердил отсутствие товара. Заказ переходит в refund_pending, затем запускается возврат со стабильным ключом. После подтверждения возврата заказ закрывается. При timeout склада сначала выясни исход резерва или обеспечь его снятие.

## Two-Phase Commit

**A 2PC coordinator asks participants to prepare, then durably decides whether all should commit or abort.**

Участники сначала готовятся, затем выполняют общее решение. Подготовленный участник может удерживать ресурсы, пока ждёт координатора.

**Пример.** До списания внутренний кошелёк готов провести €80, склад голосует против. Координатор отменяет оба шага. Уже проведённое внешнее списание обычного платёжного API этим протоколом не откатывается.

[Saga](https://microservices.io/patterns/data/saga.html) · [2PC в PostgreSQL](https://www.postgresql.org/docs/current/two-phase.html)

## Knowledge Check

Провайдер подтвердил списание, а склад не ответил. Можно ли считать резерв проваленным?

<details><summary>Answer and Explanation</summary>

Timeout означает неизвестный исход. Сначала разреши состояние по ID резерва. При отмене обеспечь снятие возможного резерва и возврат. 2PC требует поддержки prepare/commit до фиксации, поэтому возврат уже проведённого платежа остаётся отдельной операцией.

</details>

[Next: Reliable Event Delivery](10-outbox-and-resilience.md)
