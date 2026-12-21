# Relational Data Modeling

В прошлом уроке магазин хранил заказы и позиции в связанных таблицах. Теперь спроектируем эту связь и получим из неё данные для списка заказов.

## Tables and Relationships

**A table stores rows of the same kind. A relationship links rows that belong together.**

В таблице лежат записи одного типа. Связь показывает, какие записи относятся друг к другу. Перед проектированием полезно ответить, что означает одна строка в каждой таблице.

| Table | Columns | What one row represents |
|---|---|---|
| orders | id, status, created_at | Один заказ |
| order_items | id, order_id, product_id, quantity, unit_price_cents | Одна позиция заказа |
| products | id, name | Один товар в каталоге |

У заказа может быть много позиций. Каждая позиция относится к одному заказу. Заказы и товары образуют связь многие-ко-многим через order_items, где у связи есть свои атрибуты — количество и цена покупки.

## Primary and Foreign Keys

**A primary key uniquely identifies a row. A foreign key requires its non-null values to reference an existing key.**

Первичный ключ однозначно определяет строку. Внешний ключ проверяет, что указанная ссылка ведёт к существующей записи. Если ссылка обязательна, внешний ключ дополняют ограничением NOT NULL.

У заказа №42 две позиции. У обеих order_id = 42, но у каждой свой id. База отклонит вставку позиции с order_id = 99, если заказа №99 нет. Что делать при удалении заказа, зависит от бизнес-правила. Например, можно запретить удаление заказа с позициями или явно настроить каскадное удаление черновика по правилам приложения.

## Constraints

**A constraint is a database-enforced rule about valid data.**

Ограничение задаёт правило, которое база применяет при записи. Оно защищает данные и при записи из Rails, и при записи из других клиентов.

| Constraint | Rule for an order item |
|---|---|
| NOT NULL | У позиции обязательно есть order_id и quantity |
| FOREIGN KEY | order_id ссылается на существующий заказ |
| CHECK | quantity > 0 |
| UNIQUE | Пара (order_id, product_id) уникальна, **если по правилам магазина товар может быть в заказе только одной строкой** |

Проверка уникальности в приложении может дать двум параллельным запросам одинаковый ответ «позиции ещё нет». Ограничение UNIQUE не даст зафиксировать обе вставки. Для quantity нужны и NOT NULL, и CHECK: условие quantity > 0 само по себе не отклоняет NULL.

## Normalization

**Normalization organizes tables around dependencies to reduce redundant data and update anomalies.**

Нормализация раскладывает данные по таблицам с учётом зависимостей между полями. Это уменьшает число мест, которые нужно исправить при изменении одного факта.

Текущая цена относится к товару в каталоге. Цена, по которой клиент купил товар, относится к позиции заказа. Если в каталоге цена выросла со 100 до 120, оплаченный заказ должен по-прежнему показывать 100. Поэтому unit_price_cents в позиции хранит отдельный исторический факт.

Для интервью достаточно различать три шага. **1NF** убирает повторяющиеся группы вроде product_1 и product_2. **2NF** требует, чтобы неключевое поле зависело от всего кандидатного ключа, а не только от его части. **3NF** в типичном случае выносит транзитивную зависимость: если order_id определяет customer_id, а customer_id определяет текущий email клиента, текущий email хранится у клиента.

## Joins and Aggregation

**A join combines related rows. Aggregation summarizes rows by group.**

JOIN соединяет записи. INNER JOIN оставляет только совпавшие пары. LEFT JOIN сохраняет строки левой таблицы, даже когда справа совпадений нет. GROUP BY собирает строки в группы, а HAVING фильтрует уже собранные группы.

Нужно показать все заказы, включая пустые черновики, и число позиций в каждом.

~~~sql
SELECT o.id, COUNT(i.id) AS item_count
FROM orders AS o
LEFT JOIN order_items AS i ON i.order_id = o.id
GROUP BY o.id;
~~~

У черновика без позиций результат 0. COUNT(i.id) игнорирует NULL. COUNT(*) дал бы 1, поскольку LEFT JOIN всё равно вернул строку заказа. Если нужно считать только определённые позиции и при этом сохранить пустые заказы, условие по позиции помещают в ON. Для списка заказов с двумя и более позициями добавляют HAVING COUNT(i.id) >= 2.

## Window Functions and CTEs

**A window function computes over a group of related rows while keeping each row in the output. A common table expression names an intermediate query.**

Оконная функция добавляет расчёт к каждой строке. CTE через WITH даёт имя промежуточному запросу и позволяет сослаться на его результат.

Если хотим отметить самые дорогие позиции **в каждом заказе**, можно посчитать RANK() OVER (PARTITION BY order_id ORDER BY unit_price_cents DESC). Для цен 120, 120 и 80 ранги будут 1, 1 и 3. Через CTE можно выбрать все позиции с rank = 1. Если нужна ровно одна позиция, используют ROW_NUMBER с дополнительным уникальным критерием сортировки, например id.

## Knowledge Check

В списке должны остаться заказы без позиций, а количество позиций у них должно быть нулём. Какой вариант подойдёт?

- [ ] INNER JOIN и COUNT(i.id).
- [ ] LEFT JOIN и COUNT(*).
- [ ] LEFT JOIN и COUNT(i.id).

<details><summary>Answer and Explanation</summary>

Третий вариант. LEFT JOIN сохраняет пустой заказ. У соответствующей строки id позиции равен NULL, и COUNT(i.id) его не считает.

</details>

## Interview Question

*How would you model orders and order items, enforce that each item belongs to an existing order, and include empty orders in a report?*

[Next: How Transactions Interact](01-locking-and-idempotency.md)
