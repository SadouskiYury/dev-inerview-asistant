## Method lookup

**Ruby searches the receiver's method lookup chain, and super continues after the current implementation.**

`prepend` puts a module before the class in the lookup chain. `include` places it after the class. `extend` adds methods to the receiver’s singleton class lookup chain.

**Example.** A logging module prepended to a billing class wraps `charge`. Calling `super` inside the wrapper invokes the next implementation.

## Blocks, Proc and lambda

**A block is callable code. Proc wraps it as an object, and a lambda has method-like argument and return behavior.**

A lambda checks argument counts strictly and `return` exits the lambda. In a regular proc, `return` attempts to exit the method where the proc was defined. If that method has already returned, this can raise `LocalJumpError`.

**Example.** A callback saved for later execution can use a lambda so an early return exits just the callback.

## GVL and Threads

**The Global VM Lock limits how CRuby threads run Ruby code in parallel inside a Ractor.**

Within one CRuby Ractor, threads take turns running Ruby code. When one thread waits on supported network I/O, another can run. A sequence that checks a value and then writes it can still race.

**Example.** Two HTTP requests can overlap their waiting time. Sorting two large arrays in pure Ruby on separate threads in the same Ractor still shares one Ruby execution slot. Compare processes and other options in [Concurrency in Ruby](25-ruby-concurrency.md).

## Fibers

**A Fiber is a cooperatively scheduled unit of execution that can suspend and resume within a thread.**

Use `resume` and `yield` to choose switching points explicitly. A Fiber Scheduler can switch to other work while a compatible library waits on I/O. CPU-intensive code that never yields can occupy the thread indefinitely.

~~~ruby
fiber = Fiber.new do
  Fiber.yield "request started"
  "response received"
end

fiber.resume # => "request started"
fiber.resume # => "response received"
~~~

The first call to `resume` runs up to `yield` and hands control back to the caller. The second continues from the next line. A scheduler handles actual socket readiness in an asynchronous application. [Ruby Fiber](https://docs.ruby-lang.org/en/3.4/Fiber.html)

## Ractors

**A Ractor is an execution unit that can run Ruby code in parallel with other Ractors while restricting shared mutable state.**

Ractors exchange messages. Whether two Ractors can hold references to the same object depends on its shareability. Ordinary mutable objects have restricted access across Ractors.

~~~ruby
worker = Ractor.new do
  number = Ractor.receive
  number * number
end

worker.send(7)
worker.take # => 49
~~~

The main Ractor sends an integer and the worker returns its square. For CPU-intensive work, use chunks large enough to justify the communication overhead. Check library compatibility before choosing this design. [Ruby 3.4 Ractor](https://docs.ruby-lang.org/en/3.4/Ractor.html)

## Allocation and garbage collection

**Garbage collection reclaims unreachable objects. Retained objects remain live.**

Measure how quickly Ruby creates new objects and how many survive collection. A high allocation rate can increase collection frequency. A growing live set can indicate that application code keeps references longer than intended.

**Example.** If memory grows after every request, compare allocations and retained objects before changing GC settings. An unbounded results hash can keep every previous response alive.
