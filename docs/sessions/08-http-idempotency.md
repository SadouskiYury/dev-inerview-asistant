# HTTP Methods and Idempotency

## HTTP methods

**Safe requests have read-only intent. Idempotent requests have the same intended effect when repeated.**

Safe характеризует намерение клиента, idempotent — эффект повтора. GET и HEAD безопасны. PUT заменяет состояние по заданному URI, DELETE удаляет ресурс. POST передаёт данные обработчику, PATCH применяет изменение. Для POST и PATCH идемпотентность зависит от контракта приложения.

**Пример.** Повтор DELETE /drafts/42 после 204 вернул 404. При отсутствии промежуточного создания ресурса результат один: черновика нет.

## Idempotency-Key

**An idempotency key identifies the same logical operation across retries.**

Ключ повторно идентифицирует намерение. UNIQUE в области клиента и операции даёт одного победителя, отпечаток параметров выявляет повтор ключа с другим телом, завершённый результат хранится для повторного ответа.

**Пример.** POST оплаты вернул timeout. Если ключ остался in_progress, проверь исход у провайдера или повтори с тем же поддерживаемым ключом. Новый ключ может вызвать второе списание. Redis TTL не подтверждает исход платежа.

## If-Match

**If-Match makes a write conditional on a matching strong entity tag.**

Запись выполняется только при совпадении сильного ETag. Проверку версии и запись связывают атомарно.

**Пример.** Иван отправил PATCH с If-Match: "v5" после того, как Анна записала "v6". Сервер возвращает 412 и сохраняет правки Анны.

[HTTP semantics](https://www.rfc-editor.org/rfc/rfc9110.html)

## Knowledge Check

POST оплаты вернул timeout. Что делать с ключом при повторе?

<details><summary>Answer and Explanation</summary>

Сохрани прежний ключ. Сервер сопоставит просьбу с тем же намерением и восстановит результат. Новый ключ может обозначать отдельное списание.

</details>

[Next: API Contracts and Pagination](09-api-contracts.md)
