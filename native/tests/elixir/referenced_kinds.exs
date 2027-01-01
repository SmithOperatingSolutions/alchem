defmodule ReferencedKinds do
  # Clauses that tell values apart by what they are; called with one kind
  # and referenced with others.
  def kind(x) when is_integer(x), do: :integer
  def kind(x) when is_binary(x), do: :string
  def kind(x) when is_list(x), do: :list
  def kind(_), do: :other

  # Reached through references alone, and its clauses use the value.
  def small?(x) when is_integer(x), do: x < 10
  def small?(x) when is_binary(x), do: String.length(x) < 3
  def small?(x) when is_list(x), do: length(x) < 2

  def label(x) when is_integer(x), do: "n" <> Integer.to_string(x)
  def label(x) when is_binary(x), do: "s" <> x
  def label(x) when is_map(x), do: "m" <> Integer.to_string(map_size(x))

  # Plain values alone.
  def plain(x) when is_integer(x), do: :integer
  def plain(x) when is_binary(x), do: :string
  def plain(x) when is_float(x), do: :float

  def size(x) when is_binary(x), do: String.length(x)
  def size(x) when is_list(x), do: length(x)
  def size(x) when is_map(x), do: map_size(x)

  # Of two arguments.
  def add(x, acc) when is_integer(x), do: acc + x
  def add(x, acc) when is_binary(x), do: acc + String.length(x)

  # One clause, one type: as before.
  def only(x) when is_integer(x), do: x + 1

  # No clause tells them apart.
  def show(x), do: inspect(x)

  def main do
    IO.inspect(Enum.map([1, 2], &kind/1))
    IO.inspect(Enum.map(["a"], &kind/1))
    IO.inspect(Enum.map([[1], [2, 3]], &kind/1))
    IO.inspect(kind(%{}))
    IO.inspect([1, 2] |> Enum.map(&kind/1) |> Enum.uniq())
    IO.inspect(Enum.group_by([1, 2], &kind/1))
    IO.inspect(Enum.filter([1, 20, 3], &small?/1))
    IO.inspect(Enum.reject(["a", "abcd"], &small?/1))
    IO.inspect(Enum.count([[1], [1, 2]], &small?/1))
    IO.inspect(Enum.map([1, 2], &label/1))
    IO.inspect(Enum.map_join(["a", "b"], ",", &label/1))
    IO.inspect(label(%{a: 1}))
    IO.inspect(Enum.sort_by(["bb", "a"], &label/1))
    IO.inspect(Enum.map(["a", "b"], &plain/1))
    IO.inspect(Enum.map([1, 2], &plain/1))
    IO.inspect(plain(2.5))
    IO.inspect(Enum.map(["ab", "c"], &size/1))
    IO.inspect(Enum.map([[1, 2], []], &size/1))
    IO.inspect(Enum.sum(Enum.map([%{a: 1}], &size/1)))
    IO.inspect(Enum.max_by(["ab", "c"], &size/1))
    IO.inspect(Enum.reduce([1, 2], 0, &add/2))
    IO.inspect(Enum.reduce(["ab", "c"], 0, &add/2))
    IO.inspect(Enum.map([1, 2], &only/1))
    IO.inspect(show(1))
    IO.inspect(Enum.map(["b", "c"], &show/1))
    IO.inspect(Enum.map([2, 3], &show/1))
  end
end

ReferencedKinds.main()
