defmodule Point do
  defstruct x: 0, y: 0

  def new(x, y), do: %Point{x: x, y: y}

  def add(a, b), do: %Point{x: a.x + b.x, y: a.y + b.y}

  def norm2(p), do: p.x * p.x + p.y * p.y
end

defmodule UntypedShapes do
  def total(list), do: go(list, 0)

  defp go([], acc), do: acc
  defp go([h | t], acc), do: go(t, acc + h)

  def counts(words) do
    Enum.reduce(words, %{}, fn w, acc -> Map.update(acc, w, 1, &(&1 + 1)) end)
  end

  def safe_div(_, 0), do: {:error, "division by zero"}
  def safe_div(a, b), do: {:ok, div(a, b)}

  def describe(result) do
    case result do
      {:ok, v} -> "ok " <> Integer.to_string(v)
      {:error, why} -> "failed: " <> why
    end
  end

  def label(n, prefix \\ "item") when is_integer(n) do
    prefix <> "-" <> Integer.to_string(n)
  end

  def main do
    IO.inspect(total([1, 2, 3, 4, 5]))
    p = Point.add(Point.new(1, 2), Point.new(3, 4))
    IO.inspect(p)
    IO.inspect(Point.norm2(p))
    IO.inspect(counts(["a", "b", "a"]))
    IO.puts(describe(safe_div(10, 2)))
    IO.puts(describe(safe_div(1, 0)))
    IO.puts(label(3))
    IO.puts(label(4, "row"))
    IO.inspect(Enum.map([1, 2], fn n -> label(n) end))
  end
end

UntypedShapes.main()
