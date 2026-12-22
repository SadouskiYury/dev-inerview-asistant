**Enumerable provides methods for traversing, transforming, filtering, and combining collection elements.**

## each

**Runs a block for each element.**

~~~ruby
result = [1, 2, 3].each { |n| puts n }
# Prints 1, 2 and 3 on separate lines.
result # => [1, 2, 3]
~~~

## map

**Returns the result of the block for every element.**

~~~ruby
[1, 2, 3].map { |n| n * 10 }
# => [10, 20, 30]
~~~

## select and filter

**Keeps the elements for which the block returns a truthy value.**

~~~ruby
[1, 2, 3].select { |n| n.odd? }
# => [1, 3]
~~~

## reduce and inject

**Uses each block result as the accumulator for the next step.**

~~~ruby
[1, 2, 3].reduce(0) { |sum, n| sum + n }
# Accumulator: 0 → 1 → 3 → 6.
# => 6
~~~

## each_with_object

**Passes the same object to every block call and returns that object.**

~~~ruby
[1, 2, 3].each_with_object({}) do |n, squares|
  squares[n] = n * n
end
# => {1=>1, 2=>4, 3=>9}
~~~

Choose an Array for ordered values, a Hash for keyed lookups, and a Set for distinct elements. Array#each returns the original array. Array#map and Array#select create new arrays. Filter aliases select, and inject aliases reduce. When building a hash with reduce, return the hash after each mutation. With each_with_object, the return value of each block call is ignored.
