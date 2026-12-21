# Indexes and EXPLAIN

Лидерборд показывает топ-10 турнира №42, где 80 000 игроков. Страница раньше отвечала за 100 мс, а теперь иногда занимает 10 секунд. Сначала по trace или журналу запросов выясняем, действительно ли время ушло на SQL. Если запрос занял десятки миллисекунд, стоит проверить ожидание соединения и остальную обработку в Rails. В этом примере медленным оказался сам SQL.

## The Leaderboard Query

Одна строка в scores — результат одного игрока в турнире. При равных очках первым показываем игрока с меньшим ID. Это задаёт однозначный порядок.

~~~sql
SELECT player_id, score
FROM scores
WHERE tournament_id = 42
ORDER BY score DESC, player_id ASC
LIMIT 10;
~~~

## B-tree and Composite Indexes

**A B-tree index supports equality, range searches, and ordered scans. A composite index uses more than one column as its key.**

B-tree помогает искать по равенству и диапазонам и читать в порядке индекса. В составном индексе записи упорядочены сначала по первому ключу, а среди равных значений — по следующему.

Старый индекс **(tournament_id)** помогает найти участников турнира №42. Их очки пока идут в произвольном для запроса порядке. Новый индекс **(tournament_id, score DESC, player_id ASC)** помещает участников одного турнира рядом и упорядочивает их по правилам лидерборда. При равенстве по tournament_id PostgreSQL может взять первые десять строк в нужном порядке. [PostgreSQL · Indexes and ORDER BY](https://www.postgresql.org/docs/18/indexes-ordering.html)

## EXPLAIN and EXPLAIN ANALYZE

**EXPLAIN shows the chosen execution plan. EXPLAIN ANALYZE runs the statement and adds actual measurements.**

EXPLAIN показывает, как планировщик собирается выполнить запрос, включая оценку числа строк. EXPLAIN ANALYZE действительно выполняет запрос и добавляет фактические данные. BUFFERS помогает сравнить объём работы со страницами данных. При нескольких loops значение actual rows показывает среднее число строк за один проход. [PostgreSQL · Using EXPLAIN](https://www.postgresql.org/docs/18/using-explain.html)

Ниже сокращённые учебные фрагменты плана одного запроса. Числа условные. Читай от дочернего узла к родительскому: результат нижней операции становится входом для верхней.

## Before the Composite Index

~~~text
Limit                              (actual rows=10 loops=1)
  -> Sort                          (actual rows=10 loops=1)
       Sort Key: score DESC, player_id
       Sort Method: top-N heapsort
       -> Bitmap Heap Scan on scores  (actual rows=80000 loops=1)
            Recheck Cond: tournament_id = 42
            -> Bitmap Index Scan on scores_tournament_idx
                 Index Cond: tournament_id = 42
~~~

Индекс по турниру уже помог найти кандидатов. Затем Bitmap Heap Scan поднял **80 000 строк** из таблицы и передал их в Sort. Благодаря top-N heapsort сортировке достаточно держать лучших кандидатов, но всё равно нужно рассмотреть все 80 000. Десять строк у Sort и Limit — это выход, а объём входа виден у дочернего узла.

## After the Composite Index

~~~text
Limit                              (actual rows=10 loops=1)
  -> Index Scan using scores_leaderboard_idx on scores
                                   (actual rows=10 loops=1)
       Index Cond: tournament_id = 42
~~~

Index Scan начинает с нужного турнира и отдаёт строки в порядке лидерборда. Отдельная сортировка исчезла. В этом плане Limit получил свои десять строк и остановил обход. Значение actual rows = 10 описывает строки, отданные узлом, а объём работы с памятью и диском проверяем по BUFFERS и времени.

## Trade-offs

Планировщик выбирает путь по оценочной стоимости. При запросе большей части таблицы последовательное чтение может оказаться дешевле. Новый индекс занимает место и добавляет работу при INSERT и изменении score. Сравни планы на разных турнирах, задержку страницы на сопоставимой нагрузке и стоимость обновления очков. [PostgreSQL · Indexes and ORDER BY](https://www.postgresql.org/docs/18/indexes-ordering.html)

## Index Types

**An index supports specific operators and access patterns.**

Тип индекса подбирают под операторы и форму запроса. Для лидерборда нужен порядок B-tree. Для поиска по элементам массива, JSONB или full-text часто подходит GIN с нужным operator class. GiST полезен, например, для пересечений диапазонов бронирования. Hash обслуживает только равенство. Если фильтр использует выражение вроде lower(email), сравни план с индексом по этому выражению. [PostgreSQL · Index Types](https://www.postgresql.org/docs/18/indexes-types.html)

## Knowledge Check

Выбери все верные утверждения.

- [ ] В первом плане Sort рассмотрел только 10 кандидатов, потому что указано actual rows=10.
- [ ] Индекс только по tournament_id помогает найти участников, а выбор топ-10 всё ещё требует сравнить их очки.
- [ ] Во втором плане составной индекс даёт нужный порядок, поэтому отдельный Sort исчезает и Limit может остановить чтение раньше.
- [ ] Если вся страница открывается за 10 секунд, из этого уже следует, что SQL выполнялся 10 секунд.

<details><summary>Answer and Explanation</summary>

**Верны второй и третий пункты.** Объём входа Sort виден у Bitmap Heap Scan, который отдал 80 000 строк. Новый индекс позволяет получить первые десять результатов в нужном порядке. Время HTTP-запроса включает SQL, ожидание соединения и работу приложения, поэтому его нужно разложить по этапам.

</details>

[Next: Maintaining PostgreSQL](04-postgres-maintenance.md)
