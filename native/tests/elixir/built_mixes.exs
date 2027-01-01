defmodule BuiltMixes do
  def kind(x) when is_integer(x), do: :integer
  def kind(x) when is_binary(x), do: :string
  def kind(x) when is_list(x), do: :list
  def kind(x) when is_tuple(x), do: :tuple
  def kind(x) when is_map(x), do: :map
  def kind(_), do: :other

  def weight(n) when is_integer(n), do: n + 1
  def weight(l) when is_list(l), do: length(l)
  def weight(nil), do: 0

  def main do
    # Written where it is used.
    IO.inspect([1, "a", [2]])
    IO.inspect([1, [2]])
    IO.inspect([1, {2, 3}])
    IO.inspect([1, "a", {2, 3}])
    IO.inspect([1, %{a: 1}])
    IO.inspect(["a", [1], %{a: 1}])
    IO.inspect([[1], {2, 3}])
    IO.inspect([1, "a", [2], nil])
    IO.inspect([:a, [1]])
    # Bound to a name, and used.
    list = [1, "a", [2]]
    IO.inspect(list)
    IO.inspect(length(list))
    IO.inspect(hd(list))
    IO.inspect(Enum.reverse(list))
    IO.inspect(list ++ [3])
    for v <- list, do: IO.inspect(v)
    # Told apart by type tests and by clauses.
    IO.inspect(Enum.map(list, &kind/1))
    IO.inspect(Enum.map(list, fn v -> kind(v) end))
    IO.inspect(Enum.map([1, {2, 3}, %{a: 1}], fn v -> kind(v) end))
    IO.inspect(Enum.filter(list, &is_list/1))
    IO.inspect(Enum.reject(list, &is_integer/1))
    IO.inspect(Enum.count(list, fn v -> is_binary(v) end))
    IO.inspect(Enum.map(list, fn v -> if is_list(v), do: length(v), else: 0 end))
    IO.inspect(Enum.map([1, [2], nil], &weight/1))
    IO.inspect(Enum.map([1, [2], "a"], fn
      s when is_binary(s) -> 0
      n when is_integer(n) -> n + 1
      l when is_list(l) -> length(l)
    end))
    # What already held: one type, numbers, plain values, tagged values.
    IO.inspect([[1], [2, 3]])
    IO.inspect([1, 2.5])
    IO.inspect([1, "a", :b])
    IO.inspect([{:ok, 1}, {:error, "x"}])
  end
end

BuiltMixes.main()
