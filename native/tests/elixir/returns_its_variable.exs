defmodule ReturnsItsVariable do
  # A function without types that calls itself and gives a value of the
  # type its calls give it, integers by one call and strings or tuples by
  # another: what the call of itself gives is what its other ways out give.
  def final([x]), do: x
  def final([_ | rest]), do: final(rest)
  def nth([h | _], 0), do: h
  def nth([_ | t], n), do: nth(t, n - 1)
  def largest([x]), do: x
  def largest([h | t]), do: max(h, largest(t))
  def merge([], right), do: right
  def merge(left, []), do: left
  def merge([a | left], [b | right]) when a <= b, do: [a | merge(left, [b | right])]
  def merge([a | left], [b | right]), do: [b | merge([a | left], right)]
  def insert(x, []), do: [x]
  def insert(x, [h | t]) when x <= h, do: [x, h | t]
  def insert(x, [h | t]), do: [h | insert(x, t)]
  def rev([], acc), do: acc
  def rev([h | t], acc), do: rev(t, [h | acc])
  def repeat(_x, 0), do: []
  def repeat(x, n), do: [x | repeat(x, n - 1)]
  def until([], _stop), do: []
  def until([h | _], stop) when h == stop, do: []
  def until([h | t], stop), do: [h | until(t, stop)]
  def deepest([_, y | t]), do: deepest([y | t])
  def deepest([x]), do: x
  def ends([x]), do: {x, x}
  def ends([h | t]), do: {h, elem(ends(t), 1)}

  def main do
    IO.inspect(final([3, 9, 4]))
    IO.inspect(final(["kiwi", "fig", "plum"]))
    IO.inspect(final([{1, "a"}, {2, "b"}]))
    IO.inspect(nth([3, 9, 4], 1))
    IO.inspect(nth(["kiwi", "fig"], 0))
    IO.inspect(largest([3, 9, 4]))
    IO.inspect(largest(["kiwi", "fig", "plum"]))
    IO.inspect(merge([1, 4, 9], [2, 3, 10]))
    IO.inspect(merge(["fig", "plum"], ["kiwi"]))
    IO.inspect(merge([], [1]))
    IO.inspect(insert(4, [1, 3, 9]))
    IO.inspect(insert(4, []))
    IO.inspect(insert("kiwi", ["fig", "plum"]))
    IO.inspect(insert({2, "a"}, [{1, "z"}, {2, "b"}]))
    IO.inspect(rev([1, 2, 3], []))
    IO.inspect(rev(["a", "b"], ["z"]))
    IO.inspect(repeat(700, 3))
    IO.inspect(repeat("ab", 2))
    IO.inspect(until([1, 2, 3, 4], 3))
    IO.inspect(until(["a", "b"], "z"))
    IO.inspect(deepest([3, 9, 4]))
    IO.inspect(deepest(["kiwi"]))
    IO.inspect(ends([3, 9, 4]))
    IO.inspect(ends(["kiwi", "fig"]))
  end
end

ReturnsItsVariable.main()
