defmodule FunctionParameter do
  # A parameter without a type that is given functions of several types,
  # in a module whose other functions are called with several types too:
  # what the functions take and give is joined over all the calls,
  # whichever call comes first.
  def in_order(a, b) do
    if a <= b, do: {a, b}, else: {b, a}
  end
  def by(f, a, b) do
    if f.(a) >= f.(b), do: a, else: b
  end
  def same_by?(f, a, b), do: f.(a) == f.(b)
  def call(f, x), do: f.(x)
  def twice(f, x), do: f.(f.(x))
  def each(list, f), do: Enum.map(list, f)
  def keep(list, f), do: Enum.filter(list, f)

  def main do
    IO.inspect(in_order(7, 3))
    IO.inspect(in_order("b", "a"))
    IO.inspect(by(fn x -> rem(x, 10) end, 19, 23))
    IO.inspect(by(fn s -> String.length(s) end, "kiwi", "fig"))
    IO.inspect(by(fn s -> String.downcase(s) end, "Kiwi", "fig"))
    IO.inspect(same_by?(fn s -> String.downcase(s) end, "Kiwi", "kiwi"))
    IO.inspect(same_by?(fn x -> rem(x, 10) end, 19, 23))
    IO.inspect(same_by?(fn s -> String.length(s) end, "kiwi", "plum"))
    IO.inspect(call(fn s -> String.length(s) end, "kiwi"))
    IO.inspect(call(fn s -> String.upcase(s) end, "kiwi"))
    IO.inspect(call(fn x -> x * 2 end, 21))
    IO.inspect(call(fn x -> {x, x} end, 1))
    IO.inspect(twice(fn s -> s <> "!" end, "hi"))
    IO.inspect(twice(fn x -> x * 3 end, 2))
    IO.inspect(each(["a", "bb"], fn s -> String.length(s) end))
    IO.inspect(each([1, 2], fn x -> x + 1 end))
    IO.inspect(each([1, 2], fn x -> Integer.to_string(x) end))
    IO.inspect(keep(["a", "bb"], fn s -> String.length(s) > 1 end))
    IO.inspect(keep([1, 2, 3], fn x -> x > 1 end))
  end
end

FunctionParameter.main()
