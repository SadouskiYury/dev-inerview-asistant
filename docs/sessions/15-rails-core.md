# Active Record

В Rails есть команды и пользователи. У пользователя может быть несколько публикаций, а членство в команде хранит свою роль. Разберём, как из этих связей получаются запросы, что загружается в память и какие правила должна защищать БД.

## Relations and Scopes

**An Active Record relation describes a query that can be composed before it is executed.**

Relation описывает запрос. Его можно дополнять фильтром, сортировкой и лимитом до загрузки. Scope даёт имя переиспользуемому фрагменту запроса.

~~~ruby
recent = Post.where(published: true).order(created_at: :desc)
recent.limit(20).to_a # выполняет запрос и материализует модели
~~~

`where` возвращает relation, `find(id)` ищет по первичному ключу и при отсутствии записи поднимает RecordNotFound, `find_by` возвращает одну запись или nil. Сортировку укажи явно, если важно, какую из нескольких строк выберешь.

## Joins and Eager Loading

**A join combines rows for filtering or projection. Eager loading retrieves associated records before the application accesses them.**

JOIN нужен, чтобы запрос мог учитывать поля другой таблицы. Eager loading нужен, чтобы Rails заранее загрузил связанные объекты. **N+1** возникает, когда один запрос получает список, а по мере обхода выполняется отдельный запрос для каждой ещё не загруженной связи.

~~~ruby
Post.limit(20).preload(:author).each { |post| puts post.author.name }
~~~

Для этой связи в обычном сценарии будет два запроса: один за публикациями, второй за авторами по собранным ID. Для двадцати разных авторов без предварительной загрузки их могло быть до 21. Посмотри SQL-лог при сравнении.

| Method | When it helps |
|---|---|
| `joins(:author)` | Фильтруем публикации по автору. SQL JOIN сам по себе не заполняет association cache |
| `left_joins(:posts)` | Берём пользователей, включая тех, у кого нет публикаций |
| `preload(:author)` | Заранее получаем авторов отдельной выборкой |
| `eager_load(:posts)` | Грузим связь через LEFT OUTER JOIN. При has_many соединение может размножить строки SQL |
| `includes(:posts)` | Сообщаем Rails, что связь нужна при чтении. В зависимости от запроса он использует отдельную загрузку или JOIN |

Если надо выбрать пользователей с опубликованными постами, а затем показать **все** их посты, раздели фильтрацию и загрузку. Например, `User.joins(:posts).where(posts: { published: true }).distinct.preload(:posts)`. Один пользователь с двумя совпавшими постами даёт две строки JOIN, поэтому здесь нужен distinct. В условии на уже joined таблицу и в загруженной ассоциации могут требоваться разные наборы строк. [Rails · Active Record Query Interface](https://guides.rubyonrails.org/active_record_querying.html)

## Projection, Aggregation, and Batching

**Projection selects needed columns, aggregation summarizes rows, and batching bounds the number processed at once.**

Выбирай форму результата по тому, что дальше делает Ruby: вызывает методы модели, возвращает скаляр или обрабатывает большой набор порциями.

| Method | Result |
|---|---|
| `User.select(:id, :email)` | Relation, который загрузит модели только с выбранными полями. Доступ к пропущенному полю может вызвать ошибку |
| `User.pluck(:id)` | Массив значений без создания моделей на обычной незагруженной выборке |
| `User.order(:id).pick(:email)` | Одно значение из первой строки или nil |
| `User.where(active: true).exists?` | Булев ответ на вопрос о наличии |
| `User.find_each` | Обход моделями партиями. Для каждой строки можно вызвать бизнес-метод |
| `User.in_batches` | Обход порциями relation. Подходит для массовых операций в SQL |

Для списка пользователей и числа постов считай в БД: `User.left_joins(:posts).group("users.id").count("posts.id")`. Результат — хеш по ID, у пользователя без постов будет 0. Для массового обновления можно вызвать `User.where(active: false).in_batches.update_all(review_needed: true)`. Такой путь обходится без обычных model validations, callbacks и автоматического обновления timestamps. Если поведение модели обязательно, обрабатывай модели в батчах и учитывай цену.

## Association Modeling

**A join model represents a relationship as a record. A polymorphic association can reference different model types. Single-table inheritance stores a class hierarchy in one table.**

Иногда связь имеет собственные данные. Тогда удобно дать ей модель. Polymorphism отвечает на вопрос «кому принадлежит запись», а STI — «к какому подтипу относится запись из этой таблицы».

- **Join model.** У пользователя роль зависит от команды. `Membership` с `user_id`, `team_id` и `role` подходит для `has_many :through`. Уникальная пара защищает от дублирующих назначений, если членство одно на команду.
- **Polymorphic association.** Комментарий относится к публикации или задаче. В записи есть `commentable_type` и `commentable_id`. Обычный внешний ключ этой пары не может ссылаться сразу на несколько таблиц. Если целостность критична, сравни с отдельными связями.
- **STI.** Email- и SMS-уведомления имеют общий жизненный цикл и хранятся в одной таблице; колонка `type` выбирает Ruby-подкласс. Если у типов скоро появятся сильно разные обязательные поля, сравни с другими моделями хранения.

## Association Lifecycle

**Association lifecycle rules determine what happens to related records when a parent is deleted.**

Заказ и его позиции имеют разные сроки жизни в зависимости от правил продукта. Например, черновик можно удалить с позициями, а оплаченный заказ необходимо сохранить для истории.

- `dependent: :destroy` вызывает уничтожение связанных объектов вместе с их callbacks.
- `dependent: :delete_all` удаляет связанные строки напрямую, без их callbacks.
- `dependent: :nullify` обнуляет внешний ключ при допустимом NULL.
- Restrict запрещает удаление при наличии связи. Ограничение БД защищает тот же инвариант при записи из других клиентов.

[Rails · Association Basics](https://guides.rubyonrails.org/association_basics.html)

## Knowledge Check

Нужно показать пользователей, у которых есть опубликованный пост, и загрузить для каждого **все** посты. Какая связка операций подойдёт?

<details><summary>Answer and Explanation</summary>

JOIN с фильтром выбирает пользователей. distinct убирает дубли. preload отдельно загружает все их посты.

</details>

## Interview Question

*How would you retrieve unique users with published posts, show all of their posts without N+1 queries, and verify your solution?*

[Next: Reliable Rails Workflows](21-rails-concurrency.md)
