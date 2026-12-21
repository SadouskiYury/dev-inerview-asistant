# Scaling Distributed Systems

PostgreSQL, Kafka и Redis Cluster используют два общих приёма: **делят данные на части** и **держат копии**. Чтобы сравнить их на интервью, уточни, что считается частью, кто принимает запись и какую копию может читать клиент.

## Replication

**Replication maintains copies of the same data on multiple nodes.**

Репликация создаёт копии одних и тех же данных. Они помогают пережить отказ узла. В некоторых системах с них можно читать, если запрос допускает соответствующую свежесть.

**Пример.** Сервис сохранил результат турнира на PostgreSQL primary. Асинхронная реплика ещё не применила запись. Для публичного рейтинга небольшое отставание допустимо. Если игроку надо сразу показать его результат, направь это чтение на primary или дождись нужной позиции репликации. [PostgreSQL · High Availability](https://www.postgresql.org/docs/18/high-availability.html)

## Partitioning and Sharding

**Partitioning divides a dataset into parts. Sharding distributes ownership of those parts across nodes.**

Partitioning — общее название деления набора данных по ключу, диапазону или другому правилу. Sharding обычно означает, что части обслуживают разные узлы. PostgreSQL может разделить таблицу внутри одного экземпляра: месяцы истории хранятся отдельно, но всё ещё используют один primary. В Kafka сами партиции топика распределены по брокерам. Поэтому при сравнении важно назвать **единицу деления и место, где её обслуживают**.

| System | What is split | What is copied |
|---|---|---|
| PostgreSQL | Таблица результатов разбита по месяцу. Запрос за один месяц может пропустить остальные секции. При шардировании по tournament_id разные группы турниров обслуживают разные узлы | Реплика PostgreSQL копирует изменения primary. Асинхронная копия может отставать |
| Kafka | Топик состоит из партиций. Producer может направлять события одного турнира по ключу tournament_id в одну партицию. Порядок гарантируется внутри партиции | У каждой партиции есть лидер и реплики на других брокерах. Replication factor задаёт число копий, включая лидера |
| Redis Cluster | Ключи распределены по hash slots. Каждый slot принадлежит одному primary. При изменении состава кластера slots можно переносить | Replica асинхронно копирует ключи своего primary и может стать новым primary при failover |

[PostgreSQL · Table Partitioning](https://www.postgresql.org/docs/18/ddl-partitioning.html) · [Apache Kafka · Design](https://kafka.apache.org/41/design/design/) · [Redis Cluster Specification](https://redis.io/docs/latest/operate/oss_and_stack/reference/cluster-spec/)

## Hot Partitions

**A hot partition receives a disproportionate share of traffic and can limit overall throughput.**

Горячая партиция получает непропорционально много запросов. Дополнительные узлы помогают, когда нагрузку можно распределить между ними.

**Пример.** Один турнир стал популярнее всех остальных. Его PostgreSQL shard получает больше записей, Kafka partition накапливает lag, а один ключ рейтинга остаётся на одном Redis primary. Чтобы распределить нагрузку, можно дробить работу по более мелкому ключу, например по группам игроков. Перед этим реши, как потом собрать общий рейтинг и нужен ли прежний порядок событий всего турнира. Подробнее о параллелизме потребителей — в [How Kafka Works](18-kafka.md).

## Knowledge Check

Покупатель записал заказ на primary и сразу прочитал список с реплики. Заказа ещё нет. Поможет ли partitioning?

<details><summary>Answer and Explanation</summary>

Это похоже на задержку репликации. Для read-your-writes можно направить чтение на primary или дождаться применения нужного изменения. Секционирование таблицы не устанавливает гарантию свежести чтения с реплики.

</details>

## Interview Question

*How do partitioning and replication solve different problems in PostgreSQL, Kafka, and Redis Cluster? What would you check if a single tournament became a hotspot?*

[Next: Consistency Under Failure](06-cap-acid-base.md)
