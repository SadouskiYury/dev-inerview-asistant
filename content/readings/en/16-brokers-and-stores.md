**Push delivers messages to consumers. Pull lets consumers request available records.**

With push delivery the broker sends messages to subscribers. With pull delivery a consumer asks for available records. Limit outstanding work through prefetch or batch size.

| System | Storage and consumption | Useful when |
|---|---|---|
| Kafka | Partition logs, pull consumers and separate group offsets. Processing a record leaves it in the log. | Several systems need independent reads and replay. |
| RabbitMQ queues | Exchanges route messages to queues. Subscriptions typically use push. Prefetch limits unacknowledged deliveries. Publisher confirms cover broker acceptance and consumer acknowledgements cover delivery processing. | Task routing and control over acknowledgements. |
| Core NATS | Push delivery, publish/subscribe and request/reply with at-most-once delivery. Offline subscribers miss messages. | Low latency where occasional loss is acceptable. |
| NATS JetStream | Persistent streams, push or pull consumers and configurable redelivery. | Replay and acknowledgements within NATS. |

**Example.** A warehouse takes a reservation command from a queue. Its team must decide when to acknowledge the command and how to retry. Analytics needs to reread yesterday’s events, which calls for retained history and an independent position. [RabbitMQ · Confirms](https://www.rabbitmq.com/docs/confirms) · [NATS · Consumers](https://docs.nats.io/nats-concepts/jetstream/consumers) · [Kafka · Design](https://kafka.apache.org/41/design/design/)
