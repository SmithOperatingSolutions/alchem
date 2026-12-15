# An untyped function given functions whose results are of different
# types, fn -> 1 end here and fn -> "s" end there: generic in what they
# give, as Elixir takes them.
defmodule Main do
  def run(f), do: f.()

  def measure(label, f) do
    v = f.()
    IO.puts(label)
    v
  end

  def at_three(f), do: f.(3)

  def main() do
    IO.inspect(run(fn -> 1 end))
    IO.inspect(run(fn -> "s" end))
    IO.inspect(run(fn -> [:a, :b] end))
    a = measure("sum", fn -> 1 + 1 end)
    b = measure("joined", fn -> "x" <> "y" end)
    c = measure("pair", fn -> {a, b} end)
    IO.inspect(c)
    IO.inspect(at_three(fn x -> x * 2 end))
    IO.inspect(at_three(fn x -> Integer.to_string(x) end))
    IO.inspect(at_three(fn x -> x / 2 end))
  end
end

Main.main()
