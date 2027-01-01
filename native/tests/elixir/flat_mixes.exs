defmodule FlatMixes do
  def kind(x) when is_integer(x), do: :integer
  def kind(x) when is_binary(x), do: :string
  def kind(x) when is_atom(x), do: :atom
  def kind(x) when is_list(x), do: :list
  def kind(_), do: :other

  def rows(header, rows), do: List.flatten([header, rows, "end"])

  def main do
    deep = [[1], [2, 3]]
    xs = [4, 5]
    # Values of one type written at different depths.
    IO.inspect(List.flatten([1, [2, [3]]]))
    IO.inspect(List.flatten([[[1]], [2]]))
    IO.inspect(List.flatten([[1, [2]], [3]]))
    IO.inspect(List.flatten([1, [], [2]]))
    IO.inspect(List.flatten([1, [2.5]]))
    IO.inspect(List.flatten([{1, "a"}, [{2, "b"}]]))
    # Names among them, at their own depths.
    IO.inspect(List.flatten([0, xs, deep]))
    IO.inspect(List.flatten([xs, 6]))
    IO.inspect(rows("h", ["a", "b"]))
    IO.inspect(Enum.sum(List.flatten([0, xs, deep])))
    IO.inspect([1, [2, [3]]] |> List.flatten() |> Enum.reverse())
    IO.puts(Enum.join(List.flatten(["a", ["b", ["c"]]]), "-"))
    # Values of several types at different depths.
    IO.inspect(List.flatten([1, "a", [2, ["b"]]]))
    IO.inspect(List.flatten([1, [nil, 2]]))
    IO.inspect(List.flatten([nil, [1, [2]]]))
    IO.inspect(List.flatten([:a, [1, ["b"]]]))
    IO.inspect(Enum.map(List.flatten([1, ["a", [:b]]]), fn v -> kind(v) end))
    # A list of several types bound to a name, taken apart as it runs.
    x = [1, [2, [3]]]
    IO.inspect(List.flatten(x))
    IO.inspect(length(List.flatten(x)))
    IO.inspect(x |> List.flatten() |> Enum.reverse())
    y = [1, "a", [2, 3]]
    IO.inspect(List.flatten(y))
    IO.inspect(Enum.filter(List.flatten(y), &is_binary/1))
    IO.inspect(Enum.count(List.flatten(y), &is_integer/1))
    z = [[1], ["a"], 3]
    IO.inspect(List.flatten(z))
    # A list of several types written inside another.
    IO.inspect([1, "a", [2, "b"]])
    IO.inspect([1, [2, "b"], [[3, :c]]])
    IO.inspect([[1, "a"], [2, "b"]])
    n = [1, "a", [2, ["b"]]]
    IO.inspect(List.flatten(n))
    IO.inspect(Enum.filter(n, &is_list/1))
    w = [1, [2, "b"], [[3, :c]]]
    IO.inspect(List.flatten(w))
    IO.inspect(Enum.map(List.flatten(w), fn v -> kind(v) end))
    t = [[1, [2.5]], {1, 2}, [[{3, 4}]], %{a: [1]}]
    IO.inspect(List.flatten(t))
    # With a tail, put after the values as it is.
    IO.inspect(List.flatten([1, [2, [3]]], [4]))
    IO.inspect(List.flatten(x, [3]))
    IO.inspect(List.flatten(y, ["z", 9]))
    IO.inspect(List.flatten([1, ["a", [2]]], ["z"]))
    IO.inspect(List.flatten(y, x))
    IO.inspect(List.flatten([1, "a", [2]], [3, "b"]))
    # A function of clauses told plain values here and built ones there.
    IO.inspect(Enum.map([1, "a", :b], fn v -> kind(v) end))
    IO.inspect(Enum.map([1, [2, "b"], {3, 4}], fn v -> kind(v) end))
    # A string is iodata, as a list of them is.
    IO.inspect(IO.iodata_to_binary("abc"))
    IO.inspect(IO.iodata_length("abc"))
    IO.inspect(IO.iodata_to_binary(["a", "b"]))
  end
end

FlatMixes.main()
