# How Transactions Interact

В прошлом уроке мы связали заказ с его позициями. Теперь два клиента одновременно покупают товар. Нужно понять, что каждая транзакция увидит, когда ей придётся ждать и как не продать последнюю единицу дважды.

## ACID

**A transaction groups database operations into one unit of work. COMMIT makes its changes permanent, while ROLLBACK discards them.**  
Транзакция объединяет операции с базой в одну единицу работы. COMMIT фиксирует изменения, ROLLBACK их отменяет.

| Property | English definition | По-русски |
|---|---|---|
| **Atomicity** | All changes in a transaction commit together or none do. | Все изменения фиксируются вместе или вместе откатываются. |
| **Consistency** | A properly written transaction preserves the rules that keep the data valid. | Корректная транзакция сохраняет заданные правила целостности. |
| **Isolation** | The isolation level controls how concurrent transactions observe and affect each other. | Уровень изоляции определяет, что транзакции видят и как влияют друг на друга. |
| **Durability** | Committed changes survive failures covered by the database's durability guarantees. | Подтверждённые изменения сохраняются при сбоях, которые покрывают настройки долговечности. |

**Пример.** Магазин создаёт заказ и уменьшает остаток одной транзакцией. Если сохранение заказа упадёт, остаток тоже откатится. Ограничение запрещает отрицательный остаток, изоляция определяет, что видит второй покупатель, а успешный commit сохраняется после обычного перезапуска при штатных настройках долговечности.

## MVCC and Snapshots

**Multi-Version Concurrency Control keeps multiple row versions so that concurrent transactions can see the versions allowed by their snapshots.**  
MVCC позволяет PostgreSQL хранить несколько версий строки. Snapshot определяет, какую версию увидит запрос. Транзакция также видит собственные предыдущие изменения.

На складе 2 товара. A добавила ещё один, но пока не сделала COMMIT. Обычный SELECT в B прочитает прежний остаток **2** без ожидания блокировки этой строки. A и B при этом могут видеть разные версии. Если B тоже захочет изменить строку, тогда вступят в дело блокировки.

## Isolation Levels

**An isolation level defines which effects of concurrent transactions a transaction can observe and which concurrent outcomes may commit.**  
Уровень изоляции задаёт, какие изменения других транзакций доступны и какие результаты параллельной работы база разрешит зафиксировать.

Сравним уровни на одном расписании. B читает остаток обычным SELECT дважды. A меняет остаток между чтениями. Других изменений нет.

| Step | Transaction A | Transaction B |
|---|---|---|
| 1 | Начинает транзакцию и меняет остаток с 2 на 3. Изменение ещё не зафиксировано | |
| 2 | | Первый SELECT возвращает **2** |
| 3 | Делает COMMIT | |
| 4 | | Выполняет второй SELECT в той же транзакции |

| PostgreSQL level | Second SELECT | Why |
|---|---:|---|
| **Read Uncommitted** | **3** | В PostgreSQL работает как Read Committed. Незакоммиченные данные чужой транзакции по-прежнему не видны. |
| **Read Committed** · default | **3** | Каждый обычный SELECT получает снимок на начало своей команды. Второй начался после commit A. |
| **Repeatable Read** | **2** | Оба чтения используют снимок транзакции B. В этом сценарии его установил первый SELECT. |
| **Serializable** | **2** | Оба чтения используют один снимок. Результат объясняется последовательным порядком B → A, поэтому обе транзакции могут завершиться. |

**Что изменится при записи?** Если B на Repeatable Read после второго чтения попытается обновить ту же строку, PostgreSQL обнаружит, что A уже зафиксировала изменение после снимка B, и вернёт ошибку сериализации. После отката нужно **повторить всю транзакцию**, включая чтение и решение о записи. Логика решения могла опираться на старый остаток. [PostgreSQL · Transaction Isolation](https://www.postgresql.org/docs/18/transaction-iso.html)

## Read Anomalies

Продолжим с транзакциями A и B. Меняем то, что пишет A или читает B.

| Anomaly | English definition | Перевод и пример |
|---|---|---|
| **Dirty read** | A transaction reads another transaction's uncommitted changes. | Чтение чужой незафиксированной записи. B увидела бы 3 до COMMIT A, а A затем откатилась бы к 2. PostgreSQL исключает такую ситуацию на всех уровнях. |
| **Non-repeatable read** | Reading the same row again returns different data after another transaction commits a change. | Повторное чтение той же строки даёт другое значение. В основном сценарии B видит 2, затем 3 при Read Committed. |
| **Phantom read** | Running the same predicate again returns a different set of matching rows after another transaction commits. | При повторе запроса меняется состав выборки. B дважды ищет заказы со статусом pending, а A между чтениями добавляет подходящий заказ. При Read Committed он появится во второй выборке. PostgreSQL Repeatable Read исключает phantom read. |

## Write Skew

**Write skew occurs when concurrent transactions read a shared condition, update different rows, and together violate the condition.**  
Транзакции проверяют одно общее правило, меняют разные строки и вместе нарушают правило.

У магазина две точки выдачи. В каждой одна резервная единица. Правило — хотя бы одна единица должна остаться в резерве. Транзакции A и B при Repeatable Read обе видят общий запас 2. A списывает единицу из первой точки, B — из второй. Строки разные, поэтому обе могут зафиксироваться. Общий запас станет 0. При Serializable для обеих операций такой исход запрещён. PostgreSQL отменит одну транзакцию, а повтор должен заново проверить остаток. [PostgreSQL · Serializable](https://www.postgresql.org/docs/18/transaction-iso.html#XACT-SERIALIZABLE)

## Row Locks and Concurrent Writes

**A row lock prevents conflicting transactions from changing or locking the same row concurrently.**  
Блокировка строки координирует конфликтующие записи и попытки взять несовместимую блокировку. PostgreSQL обычно удерживает её до конца транзакции. Обычный SELECT продолжает читать видимую версию по MVCC.

Осталась **1 штука**. Если оба покупателя прочитают 1, вычислят новый остаток в приложении и запишут 0, база может сохранить оба заказа. Это пример **lost update**: вторая запись по старому значению затирает результат первой. Есть два способа защитить покупку:

- **Read under lock.** A берёт `SELECT … FOR UPDATE` на строке, видит 1, создаёт заказ и уменьшает остаток до 0. При Read Committed B ждёт и затем читает уже 0. Проверка и запись идут в одной транзакции.
- **Conditional update.** Для простого списания выполни одну команду `UPDATE stock SET quantity = quantity - 1 WHERE id = 42 AND quantity > 0`. При Read Committed второй UPDATE дождётся первого и перепроверит условие. Если обновлено 0 строк, покупку не подтверждаем. Заказ и списание фиксируем в одной транзакции.

FOR UPDATE блокирует найденную строку. Если строки ещё нет, он не резервирует будущий ключ. Для защиты от двух вставок используют ограничение UNIQUE. А если клиент прислал один и тот же платёж повторно, нужен отдельный [ключ идемпотентности](08-http-idempotency.md).

## Lock Waits and Deadlocks

**A deadlock occurs when transactions wait on each other in a cycle.**  
Deadlock возникает, когда транзакции ждут друг друга по кругу. PostgreSQL прерывает одну из них, чтобы остальные могли продолжить.

A заблокировала товар 42 и ждёт товар 43. B уже держит 43 и ждёт 42. Если все списания берут блокировки в одном порядке, например по возрастанию ID, такой цикл не возникнет. При deadlock откатывают и при необходимости повторяют транзакцию целиком. [PostgreSQL · Deadlocks](https://www.postgresql.org/docs/18/explicit-locking.html#LOCKING-DEADLOCKS)

| Option | English meaning | Когда подходит |
|---|---|---|
| **Default wait** | Wait for the conflicting row lock to be released. | Операции нужен именно товар 42 и она готова ждать. |
| **NOWAIT** | Fail immediately if the row cannot be locked. | Товар 42 нужен обязательно, но клиенту лучше сразу сообщить, что операция занята. |
| **SKIP LOCKED** | Skip rows that cannot be locked. | Worker подходит любая готовая задача в очереди. Он пропустит занятую №1 и попробует взять свободную №2. |

**Row lock и table lock.** Обычный SELECT берёт ACCESS SHARE на таблицу. Поэтому DDL с ACCESS EXCLUSIVE может задержать даже чтение, хотя обычная блокировка строки не мешает чтению через MVCC. Более слабые режимы row lock, например FOR NO KEY UPDATE и FOR KEY SHARE, позволяют части операций идти параллельно. Полная совместимость зависит от пары режимов. [PostgreSQL · Explicit Locking](https://www.postgresql.org/docs/18/explicit-locking.html)

В блоке Rails вернёмся к этому примеру через `with_lock`, а для конфликта двух открытых форм используем `lock_version`. [Вопросы Rails по Active Record](../02-rails.md)

## Knowledge Check

Выбери все верные утверждения.

- [ ] A ещё не сделала COMMIT. Обычный SELECT в B при Read Committed увидит прежний остаток.
- [ ] После COMMIT A второй SELECT в B при Repeatable Read увидит новый остаток.
- [ ] При Repeatable Read две транзакции могут изменить разные строки и нарушить общее правило.
- [ ] Если worker подходит любая готовая задача, SKIP LOCKED позволяет пропустить занятую.
- [ ] После serialization failure достаточно повторить последний UPDATE в той же транзакции.

<details><summary>Answer and Explanation</summary>

**Верны первый, третий и четвёртый пункты.** MVCC скрывает чужое незафиксированное изменение. Repeatable Read сохраняет прежний снимок, но допускает write skew. SKIP LOCKED подходит для очереди, если допустимо взять другую задачу. После ошибки сериализации повторяют всю транзакцию на новом снимке.

</details>

[Interactive Knowledge Check](01-locking-quiz.html)

## Interview Question

*Two customers try to buy the last item at the same time. What would each transaction see, and how would you make sure that only one order succeeds?*

[Next: Indexes and EXPLAIN](02-indexes-explain.md)
