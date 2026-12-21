# API Contracts and Pagination

## REST, gRPC and GraphQL

**REST exposes resources through a uniform interface. gRPC defines typed remote calls. GraphQL lets clients select fields from a typed schema.**

REST удобен для ресурсного HTTP API. gRPC даёт типизированные контракты и streaming. GraphQL позволяет выбирать поля, но требует контроля прав, стоимости запросов и N+1.

**Пример.** В магазине партнёр читает заказ через REST, доставка отдаёт тарифы по gRPC, мобильный экран собирает нужные поля через GraphQL.

## Backward compatibility

**A backward-compatible change preserves the behavior existing clients rely on.**

Совместимое изменение сохраняет действующий контракт. Для перехода на ломающий контракт используют новую версию в URI или media type.

**Пример.** Если поле amount было в центах, оставь его смысл и добавь amount_minor. Поле с тем же типом, но в других единицах, сломает расчёт клиента.

## Keyset pagination

**Keyset pagination seeks past the last returned ordering key.**

Keyset ищет записи после последнего ключа сортировки. Большой OFFSET требует пройти пропущенные строки. Keyset сам по себе не даёт снимок всего списка.

**Пример.** Для ORDER BY created_at DESC, id DESC следующая страница использует WHERE (created_at, id) < ($1, $2). Курсор хранит пару последней выданной записи и контекст сортировки.

## Knowledge Check

Два заказа имеют одинаковый created_at. Почему курсора только по дате недостаточно?

<details><summary>Answer and Explanation</summary>

У записей нет уникального порядка. Используй пару (created_at, id) в сортировке и курсоре.

</details>

[Next: Choosing a Message Broker](16-brokers-and-stores.md)
