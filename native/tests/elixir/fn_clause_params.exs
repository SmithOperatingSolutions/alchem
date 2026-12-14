# An anonymous function of several parameters and one clause whose
# patterns can fail: what the clause does not take is Elixir's
# FunctionClauseError, named by the fn's arity and the function it is
# written in; its parameters' types are still learned from its patterns,
# as Enum.reduce_while's accumulator is.
defmodule Shapes do
  def add(p, n) do
    f = fn {:ok, a}, b -> a + b end
    f.(p, n)
  end

  def tails(l) do
    g = fn x, [h | _], s -> x + h + String.length(s) end
    g.(1, l, "ab")
  end

  def both(l, r) do
    h = fn {:a, x}, {:b, y} -> x * y end
    h.(l, r)
  end

  def reduced(xs) do
    Enum.reduce_while(xs, {:ok, 0}, fn x, {:ok, acc} ->
      if x > 2, do: {:halt, {:ok, acc}}, else: {:cont, {:ok, acc + x}}
    end)
  end

  def reduced_by(xs) do
    Enum.reduce(xs, {:sum, 0}, fn x, {:sum, acc} -> {:sum, acc + x} end)
  end

  def zipped(xs, ys) do
    Enum.zip_with(xs, ys, fn {:n, a}, b -> a * b end)
  end
end

defmodule Main do
  def main() do
    try do
      IO.inspect(Shapes.add({:ok, 1}, 2))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.add({:no, 5}, 2))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.tails([3, 4]))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.tails([]))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.both({:a, 2}, {:b, 3}))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.both({:a, 2}, {:c, 3}))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.reduced([1, 2, 3, 4]))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.reduced_by([1, 2, 3]))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.zipped([{:n, 2}, {:n, 3}], [5, 7]))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.zipped([{:n, 2}, {:m, 3}], [5, 7]))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    k = fn {:ok, v}, w -> {v, w} end
    IO.inspect(k.({:ok, 1}, 0))
    try do
      IO.inspect(k.({:no, 1}, 0))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
  end
end
Main.main()
