# Maintaining PostgreSQL

## VACUUM and ANALYZE

**VACUUM makes obsolete row space reusable. ANALYZE collects statistics for the query planner.**

VACUUM освобождает место для повторного использования после того, как старые версии перестают быть нужны снимкам. ANALYZE обновляет статистику. Долгий снимок может мешать очистке.

**Пример.** Рейтинг часто обновляется. При росте таблицы проверь возраст старых транзакций и работу autovacuum, а при расхождении estimated и actual rows — актуальность статистики.

## Expand and contract

**An expand-and-contract migration keeps old and new application versions compatible during a rollout.**

Сначала расширяем схему совместимо, затем меняем запись и чтение, переносим старые данные и применяем итоговое ограничение.

**Пример.** Добавь nullable source. Новые процессы заполняют поле, старые ещё пишут без него. После ухода старых writers заполни пропуски порциями и введи ограничение. Отдельно проверь блокировки DDL и возможность отката кода.

## Knowledge Check

Миграция добавляет обязательное поле, пока часть Rails workers работает на старом коде. Почему нельзя сразу потребовать NOT NULL?

<details><summary>Answer and Explanation</summary>

Старые workers могут продолжать вставлять строки без поля. Сначала обеспечь совместимость и запись поля всеми процессами, затем заполни пропуски и добавь ограничение. Отдельно оцени время удержания DDL-блокировки.

</details>

[Next: Ruby Collections and Enumerable](19-ruby-collections.md)
