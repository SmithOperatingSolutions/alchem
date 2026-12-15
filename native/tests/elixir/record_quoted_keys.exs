# A map of atom keys whose values are of several types, some of its keys
# no names (written "with quotes": or :"a b" =>, an alias's Ab: or a
# word's do:), as Elixir's: read, put, updated, matched, its keys, its
# size, read with a key a variable holds. Each field is printed alone,
# as inspect writes a map's atom keys in an order of the VM's.
defmodule Main do
  def main() do
    m = %{"a b": 1, c: "x"}
    IO.inspect(m[:"a b"])
    IO.inspect(m.c)
    IO.inspect(Map.get(m, :"a b"))
    IO.inspect(Map.get(m, :"a b", 0))
    IO.inspect(Map.fetch!(m, :"a b"))
    IO.inspect(Map.has_key?(m, :"a b"))
    IO.inspect(Enum.sort(Map.keys(m)))
    IO.inspect(map_size(m))
    n = Map.put(m, :"a b", 2)
    IO.inspect(n[:"a b"])
    u = Map.update(m, :"a b", 0, fn v -> v + 10 end)
    IO.inspect(u[:"a b"])
    w = %{m | "a b": 5}
    IO.inspect({w[:"a b"], w.c})
    %{"a b": v, c: s} = m
    IO.inspect({v, s})
    case m do
      %{"a b": 1} -> IO.puts("one")
      _ -> IO.puts("other")
    end
    IO.inspect(m == %{"a b": 1, c: "x"})
    IO.inspect(m == %{:"a b" => 2, :c => "x"})
    for k <- [:"a b", :c, :d] do
      IO.inspect(m[k])
    end
    o = %{"1x": :one, Ab: 2.5, do: "d", "a-b": [1]}
    IO.inspect({o[:"1x"], o[:Ab], o[:do], o[:"a-b"]})
    IO.inspect(Enum.sort(Map.keys(o)))
    p = %{:a => 1, :b => "two"}
    IO.inspect({p.a, p.b})
  end
end

Main.main()
