# Inside Ruby

## Method lookup

**Ruby searches the receiver's method lookup chain, and super continues after the current implementation.**

Ruby ищет метод по цепочке получателя. В Ruby prepend ставит модуль перед классом, include после класса, extend добавляет методы в цепочку singleton class.

**Пример.** Модуль логирования через prepend вызывает super и оборачивает метод charge исходного класса.

## Blocks, Proc and lambda

**A block is callable code. Proc wraps it as an object, and a lambda has method-like argument and return behavior.**

Блок передают методу, Proc хранит его как объект. У lambda проверка аргументов строже, а return завершает саму lambda. У обычного Proc return пытается выйти из определившего его метода.

**Пример.** Сохранённый callback для фонового вызова удобно передать как lambda, чтобы return завершил только обработчик.

## GVL and Threads

**The Global VM Lock limits how CRuby threads run Ruby code in parallel inside a Ractor.**

В CRuby несколько потоков одного Ractor могут продвигать задачи по очереди, но в один момент Ruby-код выполняется под GVL. Когда поток ждёт поддерживаемый сетевой I/O, другой может продолжить работу. GVL не защищает цепочку «проверить значение → записать» от гонки.

**Пример.** Два потока одновременно ждут ответы от разных HTTP-сервисов. Ожидание может перекрываться. Если потоки вместо этого сортируют два больших массива на чистом Ruby, добавление потоков само по себе не даёт двух одновременно исполняемых Ruby-вычислений. Для сравнения посмотри на процессы и [Concurrency in Ruby](25-ruby-concurrency.md).

## Fibers

**A Fiber is a cooperatively scheduled unit of execution that can suspend and resume within a thread.**

Fiber приостанавливается и позже продолжает с того же места. В простом примере момент переключения задают resume и yield. Fiber Scheduler может переключать работу, когда поддерживаемая библиотека ждёт I/O. CPU-heavy код, который не отдаёт управление, продолжает занимать поток.

~~~ruby
fiber = Fiber.new do
  Fiber.yield "request started"
  "response received"
end

fiber.resume # => "request started"
fiber.resume # => "response received"
~~~

Первый resume доходит до yield и возвращает управление вызывающему коду. Второй продолжает со следующей строки. Это демонстрация паузы и продолжения. Реальное ожидание сокета координирует scheduler. [Ruby Fiber](https://docs.ruby-lang.org/en/3.4/Fiber.html)

## Ractors

**A Ractor is an execution unit that can run Ruby code in parallel with other Ractors while restricting shared mutable state.**

Ractor может выполнять Ruby-код параллельно с другим Ractor. Изменяемые объекты нельзя произвольно разделять между ними. Данные передают сообщениями, а разрешённое разделение зависит от того, является ли объект shareable.

~~~ruby
worker = Ractor.new do
  number = Ractor.receive
  number * number
end

worker.send(7)
worker.take # => 49
~~~

В примере основной Ractor передаёт целое число, второй вычисляет квадрат. Для CPU-задачи дели данные достаточно крупно, чтобы коммуникация не съела выигрыш. Перед выбором проверяй совместимость зависимостей. [Ruby 3.4 Ractor](https://docs.ruby-lang.org/en/3.4/Ractor.html)

## Allocation and garbage collection

**Garbage collection reclaims unreachable objects. Retained objects remain live.**

GC освобождает недостижимые объекты. Высокая частота аллокаций и накопление живых объектов требуют разных проверок.

**Пример.** Память растёт после каждого запроса. Сравни allocation и retained objects, прежде чем менять GC. Причиной может быть Hash с результатами без ограничения размера.

## Knowledge Check

Как изменится method lookup, если модуль логирования подключить через prepend вместо include?

<details><summary>Answer and Explanation</summary>

prepend ставит модуль перед классом, поэтому он может обернуть метод класса и вызвать его через super. include помещает модуль после самого класса в цепочке lookup.

</details>

[Next: Concurrency in Ruby](25-ruby-concurrency.md)
