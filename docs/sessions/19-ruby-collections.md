# Ruby Collections and Enumerable

**Enumerable provides methods for traversing, transforming, filtering, and combining collection elements.**

Enumerable даёт методы для обхода, преобразования, фильтрации и объединения элементов. `Array` хранит элементы по порядку, `Hash` связывает ключ со значением, `Set` хранит уникальные элементы.

Во всех примерах исходный массив — `[1, 2, 3]`. Каждый сниппет можно читать отдельно.

## each

**Runs a block for each element.** Выполняет действие для каждого элемента. У массива возвращает сам массив.

~~~ruby
result = [1, 2, 3].each { |n| puts n }
# Печатает 1, 2 и 3 на отдельных строках.
result # => [1, 2, 3]
~~~

## map

**Returns the result of the block for every element.** Собирает результат блока для каждого элемента в новый массив.

~~~ruby
[1, 2, 3].map { |n| n * 10 }
# => [10, 20, 30]
~~~

## select and filter

**Keeps the elements for which the block returns a truthy value.** Оставляет исходные элементы, прошедшие проверку. У массива `filter` — синоним `select`.

~~~ruby
[1, 2, 3].select { |n| n.odd? }
# => [1, 3]
~~~

## reduce and inject

**Uses each block result as the accumulator for the next step.** Результат блока становится следующим аккумулятором. `inject` — синоним `reduce`.

~~~ruby
[1, 2, 3].reduce(0) { |sum, n| sum + n }
# Аккумулятор: 0 → 1 → 3 → 6.
# => 6
~~~

## each_with_object

**Passes the same object to every block call and returns that object.** Передаёт один и тот же объект в каждый вызов блока. Можно менять объект внутри блока. Возвращаемое значение блока игнорируется.

~~~ruby
[1, 2, 3].each_with_object({}) do |n, squares|
  squares[n] = n * n
end
# => {1=>1, 2=>4, 3=>9}
~~~

## Knowledge Check

Что произойдёт, если заменить `each_with_object({})` на `reduce({}) { |squares, n| squares[n] = n * n }`?

<details><summary>Answer and Explanation</summary>

После первого шага результат блока равен 1, потому что присваивание возвращает записанное значение. Следующий вызов получит число в качестве аккумулятора и не сможет записать в него пару ключ–значение. Для `reduce` пришлось бы вернуть `squares` в конце блока.

</details>

[Next: Inside Ruby](14-ruby-runtime.md)
