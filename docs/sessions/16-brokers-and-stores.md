# Choosing a Message Broker

**Push delivers messages to consumers. Pull lets consumers request available records.**

При push брокер доставляет по подписке. При pull потребитель запрашивает доступные записи. Управлять перегрузкой можно в обеих моделях, например через prefetch или лимит размера выборки.

| System | Storage and consumption | Useful when |
|---|---|---|
| Kafka | Partition log, pull и отдельные offsets групп. Успешная обработка одним consumer не удаляет запись из журнала | Несколько систем должны независимо читать и повторно проигрывать поток |
| RabbitMQ queues | Exchange маршрутизирует в очереди. Подписка обычно push, prefetch ограничивает неподтверждённые сообщения. Publisher confirm и consumer ack отвечают за разные границы | Маршрутизация задач и контроль их обработки |
| Core NATS | Push, pub/sub и request/reply, at-most-once. Офлайн-подписчик пропускает сообщение | Низкая задержка и допустимая потеря сообщения |
| NATS JetStream | Персистентные streams, push/pull consumers и redelivery в зависимости от конфигурации | Нужны replay и подтверждения поверх NATS |

Пример. Склад берёт команду «зарезервируй заказ» из очереди, а аналитика хочет за вчера перечитать события. Для первой задачи нужны правила подтверждения и повторов. Для второй важна сохранённая история и независимая позиция. [RabbitMQ · Confirms](https://www.rabbitmq.com/docs/confirms) · [NATS · Consumers](https://docs.nats.io/nats-concepts/jetstream/consumers) · [Kafka · Design](https://kafka.apache.org/41/design/design/)

## Knowledge Check

Publisher получил подтверждение RabbitMQ. Можно ли считать, что склад уже выполнил резерв?

<details><summary>Answer and Explanation</summary>

Нет. Publisher confirm сообщает о приёме публикации брокером в рамках выбранного контракта, а consumer ack относится к обработке. Если склад зафиксировал резерв, но упал до ack, сообщение может прийти повторно.

</details>

[Next: How Kafka Works](18-kafka.md)
