defmodule Mixed do
  def describe(k) do
    case k do
      n when is_integer(n) -> "integer #{n}"
      s when is_binary(s) -> "string #{s}"
      a when is_atom(a) -> "atom #{a}"
      f when is_float(f) -> "float #{f}"
    end
  end

  def main do
    m = %{1 => :a, "b" => :c, d: :e}
    IO.inspect(m)
    IO.inspect(map_size(m))
    IO.inspect(Map.get(m, 1))
    IO.inspect(Map.get(m, "b"))
    IO.inspect(Map.get(m, :d))
    IO.inspect(Map.get(m, 2))
    IO.inspect(Map.get(m, "x", :none))
    IO.inspect(m[1])
    IO.inspect(m["b"])
    IO.inspect(m[:zz])
    IO.inspect(Map.fetch(m, "b"))
    IO.inspect(Map.fetch(m, 9))
    IO.inspect(Map.fetch!(m, :d))
    IO.inspect(Map.has_key?(m, 1))
    IO.inspect(Map.has_key?(m, "1"))
    IO.inspect(Map.keys(m))
    IO.inspect(Map.values(m))
    IO.inspect(Map.to_list(m))
    m2 = Map.put(m, 2.5, :f)
    IO.inspect(m2)
    m3 = Map.put(m2, 1, :z)
    IO.inspect(m3)
    IO.inspect(Map.delete(m3, "b"))
    IO.inspect(Map.drop(m3, [1, :d]))
    IO.inspect(Map.take(m3, ["b", 2.5, :nope]))
    IO.inspect(Map.merge(m, %{1 => :one, "q" => :r}))
    IO.inspect(%{m | 1 => :updated})
    IO.inspect(Map.update(m, 1, :new, fn _ -> :changed end))
    IO.inspect(Map.update(m, 7, :new, fn _ -> :changed end))
    {popped, rest} = Map.pop(m, "b")
    IO.inspect(popped)
    IO.inspect(rest)
    for {k, v} <- m do
      IO.puts("#{describe(k)} -> #{v}")
    end
    IO.inspect(Enum.map(m, fn {k, _} -> describe(k) end))
    IO.inspect(Enum.count(m))
    IO.inspect(Enum.filter(m, fn {k, _} -> is_integer(k) end))
    %{1 => first} = m
    IO.inspect(first)
    %{"b" => second, d: third} = m
    IO.inspect({second, third})
    case m do
      %{2 => _} -> IO.puts("two")
      %{"b" => v} -> IO.puts("b is #{v}")
    end
    IO.inspect(m == %{1 => :a, "b" => :c, d: :e})
    IO.inspect(m == %{1 => :a, "b" => :c})
    IO.inspect(Map.equal?(m, Map.put(m, 1, :a)))
    n = %{1 => "one", :two => 2, "three" => 3.0, 4.0 => true}
    IO.inspect(n)
    IO.inspect(Map.get(n, :two))
    IO.inspect(Map.get(n, 4.0))
    IO.inspect(Map.values(n))
    b = %{true => 1, "t" => 2}
    IO.inspect(b)
    IO.inspect(Map.get(b, true))
    e = Map.new([{1, :a}, {"x", :b}])
    IO.inspect(e)
    IO.inspect(Enum.into([{:k, 1}, {"s", 2}], %{}))
    IO.inspect(Enum.reduce([{1, true}, {"a", true}, {:b, true}], %{}, fn {k, v}, acc -> Map.put(acc, k, v) end))
    IO.inspect(Map.keys(Map.new([{2, 1}, {1, 1}, {:b, 1}, {:a, 1}, {"z", 1}, {"y", 1}, {1.5, 1}])))
  end
end

Mixed.main()
