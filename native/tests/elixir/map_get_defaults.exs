# Map.get and Keyword.get with a default of another type than the values,
# written as an if, an unless, || or &&, or given by send: the value where
# the key is there, else the default, every argument evaluated first.
defmodule Main do
  def main() do
    counts = Map.new([{:a, 1}])
    IO.inspect(Map.get(counts, :b, if(map_size(counts) > 0, do: "some", else: "none")))
    IO.inspect(Map.get(counts, :a, if(map_size(counts) > 0, do: "some", else: "none")))
    IO.inspect(Map.get(counts, :b, unless(map_size(counts) > 0, do: :x, else: :y)))
    IO.inspect(Map.get(counts, :b, "d" || "e"))
    IO.inspect(Map.get(counts, :b, :d && "d"))
    IO.inspect(Map.get(counts, :b, true && "d"))
    IO.inspect(Map.get(counts, :a, true && "d"))
    IO.inspect(Map.get(Map.new([{"k", :v}]), "j", "a" <> "b" || "c"))
    IO.inspect(Map.get(send(self(), :a) && %{a: 1}, :b, send(self(), :d) && "d"))
    IO.inspect(Map.get(send(self(), :e) && %{a: 1}, :a, send(self(), :f) && "f"))
    receive do
      m -> IO.inspect(m)
    end
    receive do
      m -> IO.inspect(m)
    end
    receive do
      m -> IO.inspect(m)
    end
    receive do
      m -> IO.inspect(m)
    end
    held = :d && "held"
    IO.inspect(Map.get(counts, :b, held))
    point = Map.new([{:x, 1}, {:y, 2}])
    IO.inspect(Map.get(point, :z, if(point.x > 0, do: "right", else: "left")))
    record = %{x: 1, y: "s"}
    keys = [:x, :z]
    IO.inspect(Enum.map(keys, fn k -> Map.get(record, k, if(k == :z, do: 2.5, else: 0.5)) end))
    IO.inspect(Enum.map(keys, fn k -> Map.get(record, k) end))
    IO.inspect(Keyword.get([a: 1], :b, if(true, do: "kw", else: "no")))
    IO.inspect(Keyword.get([a: 1], :b, :d && "kd"))
  end
end
Main.main()
