defmodule CallOrder do
  # Clauses that test for plain values only, called with plain values and
  # with a list, a map or a tuple: what each call gives does not depend on
  # which call is written first.
  def kind(x) when is_integer(x), do: :integer
  def kind(x) when is_binary(x), do: :string
  def kind(_), do: :other

  # One function for each order, since a function's calls are read in turn.
  def first(x) when is_integer(x), do: x + 1
  def first(x) when is_binary(x), do: String.length(x)
  def first(_), do: 0

  def middle(x) when is_float(x), do: "float"
  def middle(x) when is_atom(x), do: "atom"
  def middle(_), do: "neither"

  def last(x) when is_binary(x), do: x <> "!"
  def last(x) when is_boolean(x), do: "boolean"
  def last(x), do: inspect(x)

  def nothing(x) when is_nil(x), do: :nothing
  def nothing(x) when is_integer(x), do: :integer
  def nothing(_), do: :something

  # is_nil of plain values alone, with nil among them and without.
  def absent(x) when is_nil(x), do: :absent
  def absent(x) when is_integer(x), do: :integer
  def absent(_), do: :present

  def missing(x) when is_nil(x), do: "missing"
  def missing(x) when is_binary(x), do: x
  def missing(x), do: inspect(x)

  def main do
    IO.inspect({kind(3), kind("a"), kind([1, 2])})
    IO.inspect({kind(%{a: 1}), kind({1, "b"}), kind(:c), kind(2.5)})
    IO.inspect({first([1, 2]), first(3), first("abc")})
    IO.inspect({middle(1.5), middle(%{a: 1}), middle(:b), middle({1, 2})})
    IO.inspect({last("a"), last(true), last({1, "b"}), last([1, 2]), last(%{k: 1})})
    IO.inspect({nothing(3), nothing("a"), nothing(nil), nothing([1])})
    IO.inspect(Enum.map([1, 2], fn n -> kind(n) end))
    IO.inspect({absent(3), absent("a"), absent(:b), absent(2.5), absent(true)})
    IO.inspect({missing("a"), missing(nil), missing(4), missing(:nil), missing(false)})
  end
end

CallOrder.main()
