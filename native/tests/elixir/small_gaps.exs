defmodule SmallGaps do
  defmodule ShopError do
    defexception message: "shop closed"
  end

  defmodule Point do
    defstruct x: 0, y: 0
  end

  defmodule Line do
    defstruct a: %Point{}, b: %Point{x: 1, y: 1}
  end

  defmodule Lists do
    import Enum

    def doubled(xs), do: map(xs, fn x -> x * 2 end)
    def total(xs), do: xs |> filter(fn x -> x > 1 end) |> sum()
  end

  def risky(n) do
    if n == 1, do: raise("boom")
    if n == 2, do: raise(ArgumentError, "bad")
    if n == 3, do: raise(ShopError)
    n
  end

  def caught(n) do
    try do
      risky(n)
      "fine"
    rescue
      e -> "#{inspect(e.__struct__)}: #{Exception.message(e)}"
    end
  end

  def show(opts) do
    opts |> Enum.map(fn {k, v} -> "#{k}=#{v}" end) |> Enum.join(" ")
  end

  def sized(n), do: show(size: n)

  def main do
    Enum.each(1..4, fn n -> IO.puts(caught(n)) end)
    try do
      raise ArgumentError, "x"
    rescue
      e ->
        IO.puts(is_exception(e))
        IO.puts(is_struct(e))
        IO.inspect(e)
    end
    try do
      Map.fetch!(%{a: 1}, :c)
    rescue
      e in KeyError -> IO.write(Exception.message(e))
    end
    try do
      Keyword.fetch!([a: 1], :b)
    rescue
      e in KeyError -> IO.write(Exception.message(e))
    end
    IO.inspect(Lists.doubled([1, 2, 3]))
    IO.puts(Lists.total([1, 2, 3]))
    IO.inspect(%Line{})
    IO.puts(%Line{a: %Point{x: 5}}.a.x)
    IO.inspect(Map.get(%Point{x: 1}, :z, "none"))
    IO.inspect(Map.get(%Point{x: 1}, :x, 0) == 1)
    IO.puts(show(name: "x", size: 3))
    IO.puts(sized(1))
    IO.puts("%SmallGaps.Point{} is written so")
  end
end

SmallGaps.main()
