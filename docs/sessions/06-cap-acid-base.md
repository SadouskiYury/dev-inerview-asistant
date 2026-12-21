# Consistency Under Failure

## CAP

**During a network partition, a distributed system cannot guarantee both linearizability and availability for every request.**

При сетевом разрыве нельзя одновременно гарантировать единую историю с учётом времени операций (C) и результат каждого запроса к исправному узлу (A). P обозначает устойчивость к разрыву сети. CP может обслуживать часть запросов через кворум.

**Пример.** Запад подтвердил продажу, а изолированный Восток всё ещё видит остаток 1. Если он ответит 1, нарушит linearizability. Если откажет в чтении, потеряет гарантию A.

## BASE

**BASE stands for Basically Available, Soft State, and Eventually Consistent.**

Сервис продолжает отвечать, состояние меняется при доставке обновлений и при их успешной обработке копии сходятся, если новых записей нет. Конкретный срок требует отдельной гарантии.

**Пример.** Заказ и остаток изменяются в одной ACID-транзакции, а витрина догоняет запись асинхронно. Так в одной системе сочетаются ACID на записи и eventual consistency на чтении. PostgreSQL, Oracle, MySQL/InnoDB и MongoDB поддерживают транзакции. Конкретные гарантии MongoDB зависят от read и write concern.

[ACID](01-locking-and-idempotency.md#acid) · [CAP](https://www.comp.nus.edu.sg/~gilbert/pubs/BrewersConjecture-SigAct.pdf) · [BASE](https://queue.acm.org/detail.cfm?id=1394128) · [Дальше · Saga](07-saga-and-2pc.md)

## Knowledge Check

Можно ли зафиксировать заказ в ACID-транзакции и показывать клиенту eventual-consistent каталог?

<details><summary>Answer and Explanation</summary>

Да. Транзакция сохраняет инварианты записи, а асинхронно обновляемый каталог может временно отставать. Эти гарантии относятся к разным границам.

</details>

[Next: Saga and Two-Phase Commit](07-saga-and-2pc.md)
