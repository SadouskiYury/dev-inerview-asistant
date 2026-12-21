# Authorization in Rails

## Authentication and authorization

**Authentication verifies identity. Authorization decides whether an actor may perform an action on a resource.**

Аутентификация устанавливает личность, авторизация проверяет доступ к действию и объекту. Для пропущенной аутентификации HTTP использует 401 с challenge, для понятного, но запрещённого запроса — 403.

**Пример.** Анна вошла в систему, но её membership в компании A не даёт ей права читать счета компании B.

## RBAC and ABAC

**RBAC grants permissions through roles. ABAC evaluates attributes of the actor, resource, action, and environment.**

RBAC назначает права через роли, ABAC учитывает атрибуты. Храни membership и tenant-scoped roles, каталог permissions, role_permissions и назначения ролей. Внешние ключи должны защищать от межтенантных назначений.

**Пример.** Анна имеет approve до €1 000 в одной роли и право читать до €10 000 в другой. Счёт на €4 000 она не утвердит: право и подходящий лимит должны быть у одного назначения.

## Policy Objects

**A policy object evaluates access. A policy scope restricts the visible collection.**

Pundit задаёт методы политики и явный Scope. CanCanCan строит accessible_by из правил, которые умеет выразить в SQL. Policy можно вызывать вне контроллера. Проверки verify_authorized и verify_policy_scoped ловят забытые вызовы.

**Пример.** Для списка счетов загрузи grants один раз на пользователя и компанию, а запись найди в том же scope видимости. Job заново проверяет полномочия перед действием, поскольку роль могли отозвать.

[Pundit](https://github.com/varvet/pundit) · [CanCanCan](https://github.com/CanCanCommunity/cancancan)

## Session, JWT, and Webhook Signatures

**A session links a request to an authenticated user. A signed JWT protects its claims. A webhook signature authenticates the payload under the sender's signing contract.**

Cookie session связывает запрос браузера с пользователем. Для JWT проверяй подпись, разрешённый алгоритм и применимые claims, включая срок, issuer и audience. Подпись токена защищает claims. Подпись тела нужна отдельно, если по контракту проверяется содержимое webhook.

**Пример.** У запроса на просмотр счёта есть пользовательская сессия или валидный токен. У уведомления платёжного провайдера другой отправитель. Проверяем подпись на исходном теле по документации провайдера, соблюдаем допустимое окно времени и используем уникальный event ID для обработки дублей. После проверки авторизации политики всё равно применяются к нужному tenant и действию.

## Knowledge Check

Админ отозвал право в компании A, пока задача на утверждение стояла в очереди. Что делает job?

<details><summary>Answer and Explanation</summary>

Заново получает актуальные права и проверяет policy на нужном tenant и ресурсе перед действием. Scope и выбор записи должны ограничивать видимость одинаковыми правилами.

</details>

[Next: Networking: From URL to Rails](22-networking.md)
