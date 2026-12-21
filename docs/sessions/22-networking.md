# Networking: From URL to Rails

## IP Addresses, Routing, and Ports

**IP addresses identify endpoints for packet delivery across networks. Routers forward IP packets toward their destinations.**

IP отвечает за адресацию и пересылку пакетов между сетями. Маршрутизатор смотрит на адрес назначения и выбирает следующий узел по таблице маршрутизации. Доставка работает по принципу best effort. Пакеты могут потеряться, прийти повторно или поменяться местами. IPv4 и IPv6 используют разные форматы адресов.

Порт относится к TCP или UDP. IP-адрес помогает добраться до машины или сетевой точки входа, а протокол и порт помогают ОС передать данные нужному socket. Например, на одном IP могут одновременно работать HTTPS на TCP 443 и HTTP/3 на UDP 443. За публичным адресом может стоять load balancer с несколькими Rails-инстансами.

## TCP

**TCP provides a reliable, ordered byte stream between two endpoints.**

TCP устанавливает соединение через three-way handshake (`SYN → SYN-ACK → ACK`). Sequence numbers и acknowledgements помогают обнаружить пропуски и повторно передать потерянные данные. Flow control защищает принимающую сторону от переполнения, а congestion control регулирует скорость при перегрузке сети. Если кусок потока потерялся, приложение на принимающей стороне ждёт этот кусок, прежде чем получить следующие байты того же потока в нужном порядке.

**Пример.** Клиент дважды вызывает `socket.write` с JSON-строками. Сервер может получить обе строки за один `readpartial` или получить половину первой строки. Для отдельного чтения сообщений приложению нужен framing, например разделитель строк или поле с длиной сообщения.

TCP ACK подтверждает получение байтов на уровне TCP. Успех операции подтверждается прикладным ответом. Если клиент отправил платёж и получил timeout, транзакция уже могла завершиться. Отсюда возникает необходимость в [Idempotency-Key](08-http-idempotency.md).

## UDP

**UDP sends separate datagrams without establishing a transport connection or guaranteeing delivery or ordering.**

UDP передаёт отдельные датаграммы и сохраняет их границы. Встроенных повторных отправок, гарантий порядка и TCP-handshake у него нет. Приложение или протокол поверх UDP решает, как реагировать на потери и когда отправлять данные повторно.

**Пример.** В видеозвонке старый кадр после задержки может оказаться менее полезен, чем новый. Интерактивный медиапоток может предпочесть пропустить устаревшие данные и продолжить воспроизведение. Передача файла требует восстановить пропуски.

## DNS

**DNS is a distributed system that looks up records associated with domain names.**

DNS сопоставляет доменные имена с записями. `A` и `AAAA` дают IPv4 и IPv6 адрес, `CNAME` указывает на другое имя, `MX` указывает на почтовые серверы.

**Пример.** Для `api.example.com` клиент обращается к recursive resolver, если нужного ответа нет в кеше клиента. При холодном кеше resolver запрашивает root, получает направление к серверам `.com`, затем получает направление к authoritative server зоны `example.com`. Авторитетный сервер возвращает запись или alias, который нужно разрешить дальше. TTL определяет, сколько запись можно переиспользовать из кеша. Поэтому после смены адреса разные клиенты некоторое время могут попадать на разные endpoints.

Классический DNS поддерживает UDP и TCP. Например, при усечённом UDP-ответе клиент может повторить запрос по TCP.

## TLS and HTTP Versions

**TLS secures data in transit and authenticates a peer. HTTPS uses HTTP over a secure connection.**

При обычном HTTPS клиент проверяет сертификат для имени хоста и цепочку доверия. Handshake согласует параметры и позволяет сторонам вывести ключи сессии. Дальше TLS обеспечивает конфиденциальность и целостность данных между концами защищённого участка. Если TLS завершается на reverse proxy, соединение proxy → Puma настраивается отдельно.

| Version | Transport for HTTPS | Practical consequence |
| --- | --- | --- |
| HTTP/1.1 | TCP + TLS | Соединение можно переиспользовать для последовательных запросов. |
| HTTP/2 | TCP + TLS | Несколько HTTP streams делят одно TCP-соединение. Потеря TCP-сегмента может задержать доставку байтов нескольких streams. |
| HTTP/3 | QUIC поверх UDP со встроенным TLS 1.3 | QUIC обеспечивает надёжную доставку внутри каждого stream. Пропуск байтов в одном stream сам по себе не блокирует выдачу уже полученных данных другого, хотя они разделяют пропускную способность. |

## Application Protocols and Communication Models

**An application protocol defines what exchanged messages mean. The communication model defines who sends what and when.**

Для выбора начни с направления обмена и требования к результату. Нужен немедленный ответ на действие, поток обновлений от сервера, двусторонний канал или обработка через брокер? У каждого варианта свои ожидания по reconnect, retry и backpressure.

| Protocol or mechanism | Model | Example |
| --- | --- | --- |
| HTTP | Request–response | Браузер читает заказ или отправляет команду оплаты. REST описывает подход к API поверх HTTP, а JSON задаёт формат данных. |
| gRPC | RPC, unary или streaming | Сервис вызывает типизированный метод другого сервиса по контракту Protobuf. Подробнее в [API Contracts and Pagination](09-api-contracts.md). |
| Server-Sent Events (SSE) | Server → client через открытый HTTP-ответ | Интерфейс получает прогресс экспорта. Команды клиента можно отправлять отдельными HTTP-запросами. |
| WebSocket | Двусторонний поток сообщений | В чате браузер отправляет сообщения, а сервер сразу присылает входящие. После reconnect приложению может понадобиться догнать пропущенную историю. |
| MQTT | Publish/subscribe через брокер | Датчик публикует температуру в topic, а подписчики получают показания. Уровень QoS выбирают по требованиям к доставке. |
| AMQP | Обмен сообщениями через брокер | RabbitMQ маршрутизирует задачу в очередь, worker подтверждает обработку. Повторная доставка возможна, поэтому обработчик проектируют с учётом дублей. |
| SMTP | Передача почты | Почтовый сервер передаёт письмо следующему почтовому серверу. Принятие письма одним сервером ещё не означает, что оно дошло до ящика получателя. |

[Choosing a Message Broker](16-brokers-and-stores.md) разбирает, как очереди и журналы событий отличаются по хранению и доставке.

## From Browser to Puma

Для `https://api.example.com/orders/42` на холодном соединении путь обычно такой.

1. Браузер разрешает имя через DNS и получает адрес точки входа.
2. Устанавливает соединение и проходит TLS-handshake, затем шлёт HTTP-запрос.
3. CDN может вернуть сохранённый ответ. Если нужен origin, reverse proxy или load balancer направляет запрос к Puma.
4. Puma передаёт запрос Rails через Rack. Ответ идёт обратно по цепочке. Для следующего запроса браузер может использовать уже открытое соединение.

Подробнее о Rack, middleware и Rails routing в [Inside a Rails Request](20-rails-request-and-mvc.md).

## Latency and Caching

**A shared HTTP cache can reuse a response when its caching policy and cache key allow it.**

`Cache-Control` задаёт правила кеширования. `ETag` позволяет проверить существующую копию через `If-None-Match` и получить `304 Not Modified`. `Vary` указывает, какие заголовки запроса влияют на выбор представления. Для персональных данных политика должна исключать переиспользование ответа общим кешем.

**Пример.** При медленной странице раздели DNS lookup, connect, TLS, ожидание первого байта и загрузку тела. Время до первого байта включает сетевые задержки и обработку на стороне сервиса. Если запрос дошёл до origin, trace поможет отдельно увидеть ожидание connection pool, SQL и вызовы других сервисов.

## References

[TCP specification](https://www.rfc-editor.org/rfc/rfc9293) · [UDP specification](https://www.rfc-editor.org/rfc/rfc768.html) · [TLS 1.3 specification](https://www.rfc-editor.org/rfc/rfc8446.html) · [HTTP/3 specification](https://www.rfc-editor.org/rfc/rfc9114.html)

## Knowledge Check

Explain the path from an HTTPS URL to Rails. Then explain what a TCP ACK tells you if a payment request times out.

[Next: HTTP Methods and Idempotency](08-http-idempotency.md)
