# Reliable Rails Workflows

## Pessimistic and Optimistic Locking

**Pessimistic locking acquires a lock before writing. Optimistic locking verifies the version read by the writer.**

Пессимистичная блокировка заставляет конкурирующие операции ждать, оптимистичная обнаруживает, что сохранение основано на старой версии.

~~~ruby
stock.with_lock do
  raise OutOfStock if stock.quantity.zero?
  stock.update!(quantity: stock.quantity - 1)
  order.update!(state: "reserved")
end
~~~

В примере `with_lock` открывает транзакцию и берёт row lock с повторной загрузкой записи. Оба изменения относятся к одной базе. Второй checkout проверяет остаток после получения lock. HTTP-вызов к внешнему складу вынеси из транзакции. Для простой операции подходит условный UPDATE, если приложение проверяет число обновлённых строк. Для двух операторов, редактирующих одну форму, удобнее `lock_version`: передай исходную версию, обработай `ActiveRecord::StaleObjectError` и предложи сравнить правки.

## Constraints and Safe Migrations

**A database constraint enforces an invariant for every writer.**

Ограничение базы защищает инвариант при записи из Rails, job и SQL. Две validations на уникальность могут успешно прочитать отсутствие строки одновременно. Уникальный индекс выберет победителя. Для идемпотентной операции после конфликта восстанови уже сохранённый результат.

На большой таблице PostgreSQL можно строить индекс concurrent. Rails-миграция с `algorithm: :concurrently` должна выйти из стандартной DDL-транзакции через `disable_ddl_transaction!`. Перед добавлением уникальности проверь дубли и продумай, как убрать их и не создать новые во время выката. [Rails · add_index](https://api.rubyonrails.org/classes/ActiveRecord/ConnectionAdapters/SchemaStatements.html#method-i-add_index)

## Jobs, Retries, and Checkpoints

**An idempotent job can be retried without repeating its intended business effect.**

Повтор задания сохраняет один бизнес-эффект. Active Job задаёт интерфейс, а поведение доставки зависит от backend. Постановка задачи после commit устраняет чтение незакоммиченных данных, но остаётся окно падения до enqueue. Когда задачу важно восстановить, сохрани поручение рядом с бизнес-записью. См. [Transactional Outbox](10-outbox-and-resilience.md).

Два сервиса запустили экспорт одного отчёта. Уникальный бизнес-ключ выделяет одну операцию. Для трёх шагов «собрать данные → загрузить файл → отправить ссылку» храни статус каждого шага. Если upload удался, а отправка упала, новый worker продолжает с нужного шага. Если возможен сбой между upload и записью статуса, используй стабильный ключ файла и проверку результата. Lease позволяет переназначить зависшую работу, а внешний эффект должен отдельно переживать повторы.

## Testing the Behavior

**A unit test checks a rule, a request test checks the HTTP contract, and a system test exercises a browser workflow.**

Unit проверяет отдельное правило, request — поведение API, system — пользовательский сценарий. Для проверки гонки два участника должны использовать отдельные соединения и реальные транзакции.

## Feature Walkthrough

**A service object coordinates an application operation. A result object carries its outcome back to the caller.**

Service object координирует шаги сценария. Result возвращает ожидаемый итог, например созданное приглашение или причину отказа. Caller решает, как отобразить результат по HTTP. Исключительный сбой можно обработать отдельно.

**Пример.** POST приглашения проверяет право приглашать. Операция фиксирует приглашение и намерение отправить письмо. Повторный клик возвращает существующее активное приглашение через ключ или ограничение. Отправка начинается после commit. Если доставка временно недоступна, состояние приглашения сохраняется для повторной обработки. Callback на создание User здесь слишком широк: он сработал бы ещё при импорте и создании пользователя через консоль.

**Для интервью.** Выбери реальную feature. Назови проблему, лично принятое решение, как проверили отказ и как измерили результат после релиза. Для приглашений это могут быть задержка между созданием и отправкой письма, возраст очереди и доля успешных активаций. При выкате меняющейся схемы проверь совместимость версий workers и отдельно опиши безопасный rollback.

## Knowledge Check

Worker выполнил загрузку файла и упал до отметки об успехе. Что позволит продолжить работу?

<details><summary>Answer and Explanation</summary>

Стабильный идентификатор файла и проверка его состояния разрешают неизвестный исход. После фиксации шага повтор начинает со следующего. Запись прогресса в памяти исчезнет вместе с worker.

</details>

[Next: Authorization in Rails](12-authorization.md)
