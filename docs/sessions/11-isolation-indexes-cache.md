# Cache Patterns and Invalidation

Изоляция и индексы разобраны в [уроке 01](01-locking-and-idempotency.md) и [уроке 02](02-indexes-explain.md).

## Cache-aside, write-through and write-behind

**Cache-aside loads on a miss. Write-through writes through to storage synchronously. Write-behind persists changes asynchronously.**

При cache-aside приложение само заполняет кеш. Write-through синхронно обновляет основное хранилище через слой кеширования. Write-behind принимает запись раньше, чем она попадёт в основное хранилище.

**Пример.** Цена меняется со 100 до 120. При cache-aside reader может записать старые 100 после инвалидации. Версионированный ключ защищает новую запись, если читатель получает актуальную версию из надёжного источника.

## Cache stampede

**A cache stampede occurs when many requests rebuild the same expired hot entry.**

Когда горячий ключ истекает, запросы одновременно идут в БД. Для одного ключа объединяй работу или временно отдавай допустимо старое значение. TTL jitter разносит истечение разных ключей.

**Пример.** При истечении цены популярного товара один запрос заполняет кеш, остальные используют ранее сохранённую цену в пределах разрешённой давности.

## Knowledge Check

Цена поменялась на 120, кеш инвалидировали, но он снова показывает 100. Как?

<details><summary>Answer and Explanation</summary>

Читатель мог получить 100 до commit и положить её в кеш после очистки. Версия в ключе позволяет новому читателю обращаться к другому ключу при условии, что он получает актуальную версию.

</details>

[Next: Scaling Distributed Systems](05-postgres-scaling.md)
