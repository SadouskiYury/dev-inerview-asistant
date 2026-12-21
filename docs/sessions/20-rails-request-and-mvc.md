# Inside a Rails Request

## Web Server, Rack, and Middleware

**Rack defines the interface between Ruby web servers and applications. Middleware can process a request before the application and a response on its way back.**

Rack задаёт контракт вызова и ответа. Puma принимает HTTP, а Rack middleware оборачивает Rails-приложение. Reverse proxy часто завершает TLS и передаёт запрос Puma.

Путь `POST /orders`: reverse proxy → Puma → Rack middleware → Rails router → controller → ответ через middleware. Puma запускает потоки для обработки запросов. В cluster mode у него несколько процессов (workers). Если в каждом по 5 подключений к БД и workers четыре, их суммарный предел в этом приложении — 20, плюс отдельные процессы jobs. При preload до fork нельзя повторно использовать одно и то же открытое соединение в дочерних процессах.

## Model, View, and Controller

**MVC separates application data and behavior, response presentation, and request coordination.**

Model выражает данные и бизнес-поведение. Controller принимает запрос, проверяет вход и доступ, запускает нужное действие. View или serializer формирует ответ.

1. Router направляет `POST /orders` в `OrdersController#create`.
2. Controller извлекает разрешённые параметры и проверяет доступ.
3. Операция оформления атомарно создаёт заказ и резерв. Её можно разместить в service object, если она координирует несколько моделей.
4. Presenter, serializer либо view формирует представление. Правило доступного остатка остаётся у слоя записи.

Policy удобна для принятия решения о доступе, Query Object — для сложного повторяемого чтения, Form Object — для ввода, который не соответствует одной модели. Простой CRUD может обойтись стандартными Rails-классами. Turbo Frame обновляет фрагмент серверного HTML, Stimulus добавляет поведение в браузере.

## Puma Workers and Copy-on-Write

**Copy-on-write lets forked processes share unchanged memory pages until a process writes to them.**

С предварительной загрузкой Puma master загружает приложение до fork. Неизменённые страницы памяти могут быть общими. Если worker меняет страницу, ОС создаёт отдельную копию. Сетевые соединения нужно отдельно проверить на безопасность при fork. Для вручную созданных постоянных клиентов обеспечь отдельное соединение каждого процесса.

**Пример.** Четыре HTTP workers имеют пул по пять соединений. Два процесса jobs имеют пул по три. При заполнении всех пулов это до 26 соединений с этой БД. Добавление потоков без пересмотра пула может увеличить время ожидания соединения. Unicorn использует процессы, Puma — потоки внутри процессов, Falcon опирается на fibers. Сравнивай на одном workload по ожиданию I/O, CPU, RSS и tail latency.

## Turbo and Stimulus

**Turbo updates server-rendered HTML. Stimulus adds behavior to HTML elements.**

Turbo Drive ускоряет переходы, Frame заменяет участок страницы, Stream применяет точечное обновление DOM. Stimulus подключает JavaScript-поведение к элементам.

**Пример.** При отправке формы приглашения сервер возвращает обновлённый список участников. Turbo Frame обновляет список, а Stimulus показывает локальную обратную связь в форме. Если приложение должно долго работать офлайн и синхронизировать большой объём состояния на клиенте, отдельно оцени SPA и её стоимость.

## Knowledge Check

На checkout нужно запретить оформление при недостаточном остатке во всех точках входа, включая job. Где проверять правило?

<details><summary>Answer and Explanation</summary>

У общей операции записи. Она проверяет и меняет остаток в одной транзакции. Controller может дополнительно подготовить удобное сообщение для HTTP-клиента. Проверка только в форме или конкретном controller оставит другие точки входа без защиты.

</details>

[Next: Active Record](15-rails-core.md)
