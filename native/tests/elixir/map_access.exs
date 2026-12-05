defmodule MapAccess do
  def f(n), do: n * 2
  def g(n) when is_integer(n), do: n + 1

  def main do
    m = %{"a" => 1}
    s = %{"a" => "x"}
    n = %{"k" => [1, 2]}
    IO.puts(m["b"] || 7)
    if m["b"] do IO.puts("yes") else IO.puts("no") end
    case m["b"] do nil -> IO.puts("none"); v -> IO.puts(v) end
    IO.puts(m["b"] == nil)
    IO.puts(is_nil(m["a"]))
    IO.inspect(m["b"])
    x = m["b"]; IO.inspect(x)
    IO.puts("v=#{m["b"]}.")
    IO.puts(m["a"] + 1)
    x = m["a"]; IO.puts(x * 2)
    IO.puts(f(m["a"]))
    x = m["a"]; IO.puts(g(x))
    IO.inspect([m["a"], 5])
    x = m["a"]; IO.puts(Enum.sum([x, 2]))
    IO.puts(m["a"] > 0)
    IO.puts(Integer.to_string(m["a"]))
    IO.puts(if m["a"] == 1, do: "one", else: "other")
    IO.puts(String.upcase(s["a"]))
    IO.puts(s["a"] <> "!")
    IO.puts(String.length(s["a"]))
    IO.puts(length(n["k"]))
    IO.inspect(Enum.map(n["k"], fn i -> i + 1 end))
    for i <- n["k"], do: IO.puts(i)
    [h | _] = n["k"]; IO.puts(h)
    IO.puts(m["a"] * m["a"])
    if m["a"] > 0 and m["a"] < 5, do: IO.puts("in")
    t1 = {m["a"], s["a"]}; IO.inspect(t1)
    r = %{"z" => m["a"]}; IO.inspect(r)
    IO.puts(rem(m["a"], 2))
    IO.puts(Enum.at([5, 6], m["a"]))
    IO.puts(Enum.sum([m["a"], m["a"]]))
    IO.inspect(Enum.join([m["a"], m["zz"]], "-"))
    IO.inspect(Enum.reject([m["a"], m["zz"]], &is_nil/1))
    IO.inspect(is_nil(m["zz"]))
    IO.inspect(is_integer(m["a"]))
    rec = %{a: 1, b: "x"}
    IO.inspect(rec[:a])
    IO.inspect(rec[:zz])
    IO.puts(rec[:b])
    deep = %{"a" => %{"b" => 2}}
    IO.inspect(deep["a"]["b"])
    IO.inspect(deep["x"]["b"])
    IO.puts(deep["a"]["b"] + 1)
    opts = [m: %{"k" => 1}]
    IO.inspect(opts[:m]["k"])
    IO.inspect(opts[:z]["k"])
    IO.inspect(Map.get_and_update(m, "a", fn v -> {v, 5} end))
    IO.inspect(Map.get_and_update(m, "z", fn v -> {v, 5} end))
    IO.inspect(Map.pop(m, "z", 0))
  end
end

MapAccess.main()
