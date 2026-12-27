defmodule NumberThenBuilt do
  # A parameter without a type that one call gives an integer and another
  # a float is a number; a call that gives it a tuple, a list or a map
  # besides makes it of any type, as one given integers and strings is.
  def same(a, b), do: a == b
  def big(a, b), do: max(a, b)
  def id(x), do: x
  def twice(x), do: {x, x}
  def show(x), do: inspect(x)
  def one(x), do: [x]
  def later(x), do: x
  def first(a, _b), do: a

  def main do
    IO.inspect(same(3, 7))
    IO.inspect(same("pear", "pear"))
    IO.inspect(same(1.5, 0.5))
    IO.inspect(same({1, "b"}, {1, "b"}))
    IO.inspect(same([1, 2], [1, 2, 0]))
    IO.inspect(same(true, false))
    IO.inspect(same(:pear, :pear))
    IO.inspect(big(3, 7))
    IO.inspect(big(1.5, 0.5))
    IO.inspect(big({1, "b"}, {1, "a"}))
    IO.inspect(big("pear", "apple"))
    IO.inspect(big([1, 2], [1, 2, 0]))
    IO.inspect(id(1))
    IO.inspect(id(2.5))
    IO.inspect(id(%{a: 1}))
    IO.inspect(id({:ok, 2}))
    IO.inspect(twice(1))
    IO.inspect(twice(2.5))
    IO.inspect(twice([3]))
    IO.puts(show(1))
    IO.puts(show(2.5))
    IO.puts(show({1, 2.5}))
    IO.puts(show(["a"]))
    IO.inspect(one(1))
    IO.inspect(one(2.5))
    IO.inspect(one({1, 2}))
    IO.inspect(later({1, 2}))
    IO.inspect(later(1))
    IO.inspect(later(2.5))
    IO.inspect(later("s"))
    IO.inspect(first(1, 2.5))
    IO.inspect(first(2.5, {1, 2}))
    IO.inspect(first({1, 2}, 1))
  end
end

NumberThenBuilt.main()
