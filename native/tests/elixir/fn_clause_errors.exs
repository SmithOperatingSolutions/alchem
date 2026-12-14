# What an anonymous function's clauses do not take is Elixir's
# FunctionClauseError, named by the fn's arity and the function it is
# written in, whatever the shape of its clauses.
defmodule Shapes do
  def literal(x) do
    f = fn 1 -> :one end
    f.(x)
  end

  defp listed(n, l) do
    f = fn [h | _] -> h + n - 1 end
    f.(l)
  end

  def listed_of(n, l), do: listed(n, l)

  def guarded(a, x, b \\ 0) do
    _ = a + b
    f = fn y when y > 5 -> :big end
    f.(x)
  end

  def inner(x) do
    f = fn y when y > 0 ->
      case y do
        5 -> :five
      end
      0 -> :zero
    end
    f.(x)
  end
end

defmodule Outer.Inner do
  def make(v) do
    f = fn :x -> 1 end
    f.(v)
  end
end

defmodule Main do
  def main() do
    try do
      IO.inspect(Shapes.literal(1))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.literal(3))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.listed_of(1, [7, 8]))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.listed_of(1, []))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.guarded(1, 9))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.guarded(1, 2))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Outer.Inner.make(:x))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Outer.Inner.make(:y))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.inner(3))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    f = fn 1 -> :a; 2 -> :b end
    try do
      IO.inspect(f.(hd(Enum.drop([2, 3], 0))))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(f.(hd(Enum.drop([2, 3], 1))))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    g = fn {:ok, v} -> v end
    try do
      IO.inspect(g.(hd(Enum.drop([{:ok, 4}, {:error, 4}], 0))))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(g.(hd(Enum.drop([{:ok, 4}, {:error, 4}], 1))))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    h = fn <<c>> -> c end
    try do
      IO.inspect(h.(hd(Enum.drop(["a", "ab"], 0))))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(h.(hd(Enum.drop(["a", "ab"], 1))))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    m = fn %{k: v} -> v end
    try do
      IO.inspect(m.(hd(Enum.drop([%{k: 5}, %{j: 5}], 0))))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(m.(hd(Enum.drop([%{k: 5}, %{j: 5}], 1))))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    two = fn 0, b -> b; a, 0 -> a end
    try do
      IO.inspect(two.(hd(Enum.drop([0, 2], 0)), 3))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(two.(hd(Enum.drop([0, 2], 1)), 3))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    pair = fn {a, b} -> a + b end
    try do
      IO.inspect(pair.(hd(Enum.drop([{1, 2}], 0))))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    ledger = fn
      {:credit, amt}, acc -> acc + amt
      {:debit, amt}, acc -> acc - amt
    end
    try do
      IO.inspect(ledger.(hd(Enum.drop([{:credit, 5}, {:refund, 5}], 0)), 10))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(ledger.(hd(Enum.drop([{:credit, 5}, {:refund, 5}], 1)), 10))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    words = fn :a -> 0; :b -> 1 end
    try do
      IO.inspect(words.(hd(Enum.drop([:a, :b, :c], 0))))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(words.(hd(Enum.drop([:a, :b, :c], 1))))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(words.(hd(Enum.drop([:a, :b, :c], 2))))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
  end
end

Main.main()
