# Redis and Elasticsearch

## Redis Data Structures

**Redis is an in-memory data store with purpose-built data structures and configurable persistence.**

Redis хранит данные в памяти и предоставляет структуры для разных задач. String подходит для счётчика, Hash — для набора полей, Sorted Set — для рейтинга. Pub/Sub доставляет онлайн-подписчикам. Streams хранят записи и поддерживают позиции и подтверждения групп.

Для топ-10 турнира можно хранить очки в Sorted Set, если правила разрешают восстановить рейтинг из PostgreSQL. TTL задаёт срок жизни ключа, eviction освобождает память при давлении. Для длительного хранения и восстановления выбирают настройки RDB/AOF и отдельно оценивают отставание реплик.

## Atomicity and Distributed Leases

**A lease grants time-limited ownership. A fencing token lets a receiver reject stale writers.**

Lease даёт право на ограниченное время. Базовый шаблон Redis использует `SET key token NX PX ttl` и атомарное освобождение только для текущего владельца. `MULTI/EXEC` выполняет очередь команд без вклинивания других клиентов, но ошибка внутри исполнения не откатывает соседние команды. Pipeline уменьшает сетевые обмены.

Worker A завис до истечения TTL. B взял новый lease и записал результат. Если A проснулся, он может записать устаревшие данные. Защиту даёт проверка версии или fencing у хранилища. Redlock требует собственных предположений о времени и отказах. Для инварианта в PostgreSQL сначала рассмотри ограничение или атомарную запись в самой базе. [Redis locks](https://redis.io/docs/latest/develop/clients/patterns/distributed-locks/) · [Redis transactions](https://redis.io/docs/latest/develop/using-commands/transactions/)

## Elasticsearch as a Search Projection

**Elasticsearch indexes documents for search and analytics. Refresh controls when updates become searchable.**

Elasticsearch хранит документы с mapping. Поле `text` анализируется для поиска по словам, `keyword` подходит для точных значений и агрегации. Primary shards распределяют части индекса, replicas дают копии шардов. Видимость в поиске после refresh и долговечность записи — разные свойства.

Товар переименовали в PostgreSQL. Поисковый индекс догоняет через события или CDC. Запоздалое событие со старой версией не должно затереть новое имя. Для перестроения индекса можно заполнить новый индекс, догнать изменения и переключить alias. В checkout используй авторитетные данные, если свежесть обязательна. [Elastic · Near real-time search](https://www.elastic.co/guide/en/elasticsearch/reference/8.19/near-real-time.html)

## Knowledge Check

Карточка товара в БД обновилась, а поиск ещё находит её по старому названию. Какие две задержки проверить?

<details><summary>Answer and Explanation</summary>

Проверь, доставлен ли апдейт из БД в индекс, затем виден ли уже индексированный документ после refresh. Это два отдельных участка.

</details>

[Cache Patterns and Invalidation](11-isolation-indexes-cache.md)

[Next: Cache Patterns and Invalidation](11-isolation-indexes-cache.md)
