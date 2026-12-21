A threaded Puma application caches prices in process memory and calls three external providers. Protecting shared state and limiting simultaneous work require different mechanisms.

## Threads, Processes, and the GVL

Concurrent tasks progress over overlapping periods. Parallel tasks execute simultaneously. In CRuby, threads in one Ractor compete for the GVL to execute Ruby code. Network waits can overlap. Compare processes for CPU-heavy Ruby and threads or a compatible Fiber Scheduler for I/O. Fibers share a thread cooperatively. Processes have separate memory, so a mutex in one Puma worker cannot protect other processes or hosts.

## Race Conditions and Mutex

A mutex permits one holder at a time. Two threads can both read a stock count of one before updating. Put the entire check and decrement inside the same `mutex.synchronize` so the second thread sees zero. The GVL alone cannot make this sequence atomic. Enforce shared stock across workers in the database.

Synchronization releases the lock even on exceptions. Keep network waits outside the critical section where possible. If A holds X and waits for Y while B holds Y and waits for X, they can deadlock. Establish one acquisition order and avoid reacquiring a [Ruby mutex](https://docs.ruby-lang.org/en/3.4/Thread/Mutex.html) in the same thread.

## Semaphores, Queues, and Backpressure

A counting semaphore limits concurrent holders. Three simultaneous requests do not imply three requests per second. Model three permits with a shared queue.

~~~ruby
permits = SizedQueue.new(3)
3.times { permits.push(Object.new) }

def fetch_quote(permits, provider)
  permit = permits.pop
  begin
    provider.quote # Configure connection and read timeouts.
  ensure
    permits.push(permit)
  end
end
~~~

Share this queue across threads in one process. The example blocks on pop. Bound the wait or reject excess work for interactive requests. For background jobs use a limited worker pool and a [bounded queue](https://docs.ruby-lang.org/en/3.4/Thread/SizedQueue.html). A full queue forces producers to wait, defer or reject work. Creating a new thread per request can still leave many threads waiting for permits.

## Rails and Connection Pools

Count connection limits across all processes including jobs. Wrap manually created threads that call Rails code in the Rails Executor and borrow connections only while needed. Measure busy connections and checkout delays before increasing Puma threads.
