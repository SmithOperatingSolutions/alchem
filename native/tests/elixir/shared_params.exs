defmodule Main do
  def same(a, b), do: a == b
  def twice(f, x), do: f.(f.(x))
  def apply_once(f, x), do: f.(x)
  def pair(a, b), do: {a, b}

  def main do
    IO.inspect(same(1, 2))
    IO.inspect(same("a", "a"))
    IO.inspect(twice(fn n -> n + 1 end, 2))
    IO.inspect(twice(fn s -> s <> "!" end, "hi"))
    IO.inspect(apply_once(fn s -> byte_size(s) end, "abc"))
    IO.inspect(apply_once(fn n -> Integer.to_string(n) end, 42))
    IO.inspect(pair(1, 2))
    IO.inspect(pair("a", "b"))
    IO.inspect(pair(3, "c"))
  end
end

Main.main()
