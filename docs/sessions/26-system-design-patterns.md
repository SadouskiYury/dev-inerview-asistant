# Designing for Failure

На checkout один из платёжных провайдеров отвечает медленно, склад иногда возвращает timeout, а витрина получает обновления через брокер. На интервью для каждого паттерна назови конкретный сбой, допустимый результат и цену решения.

## Resilience Patterns

| Pattern | English definition | По-русски и на примере |
|---|---|---|
| **Timeout and deadline** | A timeout bounds a wait. A deadline bounds the overall operation. | Таймаут ограничивает ожидание этапа, дедлайн — весь запрос. Из 800 мс выделяем часть на соединение и ответ провайдера, оставляем время на обработку результата. |
| **Retry and exponential backoff with jitter** | Retry repeats a transient failure. Exponential backoff grows the delay, and jitter spreads attempts over time. | Повторяем временный сбой. При full jitter пауза случайна в диапазоне от 0 до min(cap, base × 2ⁿ). Ставим общий дедлайн, предел попыток и retry budget. Для списания используем один ключ. |
| **Circuit breaker** | A circuit breaker stops calls to a failing dependency and probes for recovery. | Normal (closed) пропускает запросы, open быстро отклоняет, half-open пропускает ограниченное число проб. Для двух независимых провайдеров выбирай отдельное состояние breaker. |
| **Rate limiting** | A rate limiter bounds the number of operations over time. | Token Bucket допускает краткий burst, Sliding Window считает обращения за подвижное окно, Leaky Bucket в варианте очереди выпускает работу с заданной скоростью. Для клиентской квоты можно вернуть 429 и Retry-After. |
| **Bulkhead** | A bulkhead isolates resources so one failure does not consume all capacity. | Для платежей и каталога отдельные пулы или ограничения параллелизма. Медленный провайдер не займёт все ресурсы каталога. |
| **Backpressure and load shedding** | Backpressure slows producers. Load shedding rejects work beyond usable capacity. | Ограничь очередь. Если новый запрос всё равно не уложится в deadline, откажи быстро. Сохрани ресурсы для уже принятых операций. |
| **Graceful degradation** | Graceful degradation preserves useful behavior when some capabilities fail. | При недоступном складе каталог может показать допустимо старый остаток. Подтверждение покупки требует действительного резерва. |

На одном сетевом сбое выбери один слой повторов. Если три слоя выполняют по три попытки, одна операция может вызвать 27 запросов к зависимости. Настрой таймауты по наблюдаемой задержке, реши что повторять, ограничь параллелизм и измеряй процент timeout, retry rate, открытие breaker и глубину очереди. [AWS · Timeouts, retries, and backoff with jitter](https://aws.amazon.com/builders-library/timeouts-retries-and-backoff-with-jitter/)

## Messaging and Workflow Patterns

| Pattern | English definition | По-русски и на примере |
|---|---|---|
| **Transactional Outbox** | Persist a message alongside the local business change. | Заказ и поручение на отправку фиксируются вместе. Relay может отправить дубль, если упадёт после публикации. [Outbox lesson](10-outbox-and-resilience.md) |
| **Inbox and idempotent consumer** | Record the message identity and guard the local effect against replays. | Записываем event_id с уникальным ограничением в одной транзакции с резервом. Для разных событий об одной бизнес-операции может понадобиться ещё ключ самой операции. |
| **Saga** | Coordinate local commits and compensate when later steps fail. | Если склад отказал после оплаты, инициируем самостоятельный возврат. При timeout сначала выясняем судьбу резерва. [Saga and 2PC](07-saga-and-2pc.md) |
| **Dead-letter queue** | A dead-letter queue holds messages requiring separate handling. | После исчерпания политики повторов сохраняем исходный ID и причину. Нужны alert, владелец, исправление и безопасный replay. |
| **CQRS** | CQRS separates command and query models. | Оформление заказа защищает инварианты, витрина читает отдельную модель. Модели могут жить в одной БД или разных, если это нужно нагрузке. |
| **Event sourcing** | Event sourcing stores state changes as the authoritative history. | Состояние заказа восстанавливаем из журнала событий. Обсуди эволюцию схемы, replay и построение проекций. Обычная публикация событий после изменения таблицы сама по себе этого не делает. |
| **Cache-aside** | With cache-aside the application loads data on a cache miss. | Каталог берёт карточку из Redis или основной БД. Нужно учесть протухание, stampede и гонку заполнения после инвалидации. [Cache lesson](11-isolation-indexes-cache.md) |

## Architecture and Code Patterns

| Pattern | Where it helps |
|---|---|
| **Adapter / Anti-Corruption Layer** | Переводит форматы и значения внешней системы в свою модель. Два платёжных провайдера возвращают разные статусы. |
| **Strategy / Factory** | Strategy выбирает алгоритм по общему контракту. Factory создаёт нужный объект. Способ вычисления комиссии передаём как стратегию, а конфигурация выбирает её фабрикой. |
| **Decorator / Facade** | Decorator оборачивает поведение объекта, Facade упрощает доступ к подсистеме. Метрики оборачивают клиент, а единый gateway скрывает нескольких провайдеров. |
| **Observer / Publish–Subscribe** | Подписчики реагируют на событие отправителя. Для межсервисного вызова обсуди доставку, порядок, ошибки и наблюдаемость. |
| **Strangler Fig** | Gradually replaces behavior by routing selected traffic to a new implementation. Переносим один endpoint из монолита и сверяем результат по заранее заданной метрике. |
| **Service discovery / API gateway** | Discovery находит адрес экземпляра. Gateway маршрутизирует внешние запросы и применяет общие правила. Сервис по-прежнему проверяет доступ к своим объектам. |

[Azure Architecture Center · Pattern catalog](https://learn.microsoft.com/en-us/azure/architecture/patterns/)

## Knowledge Check

Провайдер замедлился. Новые запросы занимают потоки, три слоя делают retry, а приложение не знает, произошло ли списание после timeout. Какие меры применишь и что изменит каждая?

<details><summary>Answer and Explanation</summary>

Сначала ограничить deadline, число параллельных обращений и очередь. Оставить повторы на одном уровне с budget и jitter. Breaker уменьшит нагрузку на явно недоступного провайдера. Для списания со неизвестным исходом сохранить тот же ключ и проверить статус. Возврат ошибки клиенту не говорит, было ли списание зафиксировано.

</details>

[Next: Designing a Checkout System](23-system-design.md)
