defmodule MixedMore do
  def main do
    m = %{1 => :a, "b" => :c, 2.5 => :e}
    IO.inspect(Map.filter(m, fn {k, _} -> is_integer(k) or is_binary(k) end))
    IO.inspect(Map.reject(m, fn {k, _} -> is_number(k) end))
    IO.inspect(Map.split_with(m, fn {k, _} -> is_float(k) end))
    IO.inspect(Map.merge(%{1 => 10, "b" => 20}, %{1 => 1, "c" => 3}, fn _k, a, b -> a + b end))
    IO.inspect(Map.intersect(m, %{1 => :z, "q" => :r}))
    IO.inspect(Map.from_keys(Map.keys(m), 0))
    keys = Map.keys(%{"b" => 0, 2 => 0, :c => 0, 1.5 => 0, true => 0})
    IO.inspect(Enum.sort(keys))
    IO.inspect(Enum.sort(keys, :desc))
    IO.inspect(Enum.min(keys))
    IO.inspect(Enum.max(keys))
    IO.inspect({:ok, m})
    IO.inspect([m, %{1 => :q, "x" => :y}])
    IO.inspect(%{"outer" => m})
    IO.inspect([found: m])
    IO.inspect(m, label: "m")
    IO.inspect({1, m}, label: "t", width: 20)
    IO.puts(inspect(m, pretty: true, width: 10))
    m |> IO.inspect(label: "piped")
    m |> IO.inspect()
    IO.inspect(%{1 => "one", 2 => "two", 3 => "three", 4 => "four", 5 => "five", "six" => 6, "seven" => 7, "eight" => 8})
    IO.puts(JSON.encode!(%{1 => "a", "b" => 2, 3 => 1.5, 4 => true}))
    IO.puts(JSON.encode!(%{2.5 => 1, "k" => 2}))
  end
end

MixedMore.main()
