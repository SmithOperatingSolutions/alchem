# A map literal of atom keys whose values are of several types, read with
# a key held in a variable: m[k], Map.get/2 and Map.get/3, piped too, of
# a key it has and one it has not, as Elixir's.
defmodule Punto do
  defstruct x: 0, label: "p"
end

defmodule Main do
  def read(m, k), do: m[k]

  def main() do
    m = %{a: false, c: :on}
    k = :c
    IO.inspect(m[k])
    IO.inspect(Map.get(m, k))
    j = :zz
    IO.inspect(m[j])
    IO.inspect(Map.get(m, j))
    IO.inspect(Map.get(m, j, :default))
    IO.inspect(m.a and true)
    IO.inspect(m |> Map.get(k))
    n = %{count: 3, name: "ann", ratio: 1.5, tag: :t}
    for key <- [:count, :name, :ratio, :tag, :other] do
      IO.inspect(n[key])
      IO.inspect(Map.get(n, key, 0))
    end
    IO.inspect(read(%{a: 1, b: "two"}, :b))
    p = %Punto{x: 4}
    for key <- [:x, :label, :__struct__, :y] do
      IO.inspect(Map.get(p, key))
    end
    keys = Map.keys(m)
    IO.inspect(Enum.map(Enum.sort(keys), fn key -> m[key] end))
  end
end

Main.main()
