An interviewer may show you two correct implementations and ask which will scale better. Define the input size and the cost you want to measure, such as time, additional memory, SQL query count or bytes transferred.

## What Big O Measures

**Big O describes an asymptotic upper bound on how a cost grows with input size.**

You can bound worst-case, average or amortized costs independently. A linear bound gives no specific runtime. Use Θ(n) when linear growth is both an upper and a lower bound.

| Complexity | Example |
|---|---|
| O(1) | Access an array element by index. |
| O(log n) | Find a value by binary search in a sorted array. |
| O(n) | Sum n values. |
| O(n log n) | Sort n values with merge sort. |
| O(n²) | Check every pair of values. |
| O(n!) | Visit every permutation of n objects. |

Distinguish the value of a factorial from the work needed to compute it. A straightforward recursive factorial uses a linear number of calls and multiplications. Account separately for the cost of arithmetic on increasingly large integers.

## Worst Case, Average Case, and Amortized Cost

**Worst-case cost bounds the most expensive input. Average-case cost depends on an input distribution. Amortized cost spreads expensive operations over a sequence.**

Always state your assumptions about the input distribution when giving an average. An amortized bound can hold for a whole sequence even when individual operations are expensive.

**Example.** Appending to a dynamic array usually takes one step. Resizing can copy n elements. When capacity grows geometrically, n appends cost O(n) in total, so an append has amortized O(1) cost.

## Common Data Structures

| Structure | Typical operations | What to watch for |
|---|---|---|
| **Array** | Index O(1), search by value O(n), append amortized O(1) | Inserting at the start or middle may shift many elements. |
| **Hash / Set** | Expected O(1) lookup with normal assumptions about hashing and key size | Collisions affect cost. Hashing a long key takes time. |
| **Linked list** | Insert after a known node O(1), find a node O(n) | Deletion may require the previous node. |
| **Stack / Queue** | Push and pop or enqueue and dequeue in O(1) with a suitable implementation | Searching for an arbitrary value takes O(n). |
| **Balanced BST** | Search, insert and delete O(log n) | An unbalanced tree can grow to height O(n). |
| **Binary min-heap** | Read the minimum in O(1), insert or extract in O(log n) | Finding an arbitrary element still takes linear time. |

## Linear and Binary Search

**Binary search halves the remaining search interval at each step.**

Binary search on an array requires sorted data and fast indexed access. For a single query over unsorted data, scanning the array is often cheaper than sorting first.

~~~ruby
ids = [10, 20, 40, 80]
ids.bsearch { |id| id >= 30 } # => 40
~~~

The predicate changes from false to true once. Ruby returns the first matching value. Doubling the array size adds about one more search step.

## Sorting Trade-offs

**A stable sort preserves the relative order of records with equal keys. An in-place sort rearranges data within the original storage, subject to its auxiliary-space bound.**

Include stack space when discussing the memory cost of a recursive implementation.

| Algorithm | Time | Trade-off |
|---|---|---|
| **Bubble sort** | O(n²) average and worst case. O(n) on sorted input with early exit. | Swapping only strictly inverted neighbors preserves stability. Auxiliary space is O(1). |
| **Merge sort** | O(n log n) worst case for the standard implementation. | Split the array in half and merge sorted halves. A typical array implementation uses O(n) extra space and can be stable. |
| **Quicksort** | Expected O(n log n) with a random pivot under standard partition assumptions. Worst case O(n²). | Poor pivots repeatedly leave nearly all values on one side. Three-way partitioning helps with many equal keys. |

A Ruby implementation using `partition` allocates new arrays. Calling `delete_at` mutates the input. Account for these allocations before claiming the memory bound of an in-place quicksort.

## Backend Example

During reconciliation, match n events against m local payments. Calling `find` on an array inside the outer loop takes up to O(n × m) comparisons.

~~~ruby
payments_by_id = payments.to_h { |payment| [payment.id, payment] }
events.each do |event|
  payment = payments_by_id[event.payment_id]
  reconcile(event, payment) if payment
end
~~~

Assuming unique payment IDs and expected constant-time hash lookup, building the index and matching events takes **O(n + m)** time and **O(m)** additional space. For data that exceeds process memory, consider a database JOIN or batched queries. Measure database calls separately from Ruby allocations.
