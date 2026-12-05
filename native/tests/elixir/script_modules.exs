Logger.configure(level: :none)

defmodule Shapes do
  def run(n) do
    try do
      IO.puts(div(10, n))
    rescue
      ArithmeticError -> IO.puts("bad")
    end
  end

  def lines(items) do
    Enum.each(items, fn item -> IO.puts(item) end)
    IO.puts(length(items))
  end
end

defmodule Tally do
  def total(items), do: Enum.sum(items)
end
count = Tally.total([1, 2, 3])
IO.puts("count #{count}")
Shapes.run(2)
Shapes.run(0)
Shapes.lines([])
Shapes.lines(["a", "b"])
line = IO.read(:stdio, :line)
IO.puts(line == :eof)

pairs =
  [1, 2, 3]
  |> Enum.map(fn n -> {n, n * n} end)

IO.inspect(pairs, label: "pairs", width: 20)
m = %{a: 1}
IO.inspect(m)
