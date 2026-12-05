defmodule TryTails do
  def fetch(map, key) do
    try do
      {:ok, Map.fetch!(map, key)}
    rescue
      KeyError -> {:error, :missing}
    end
  end

  def safe(n) do
    try do
      if n > 2 do
        {:ok, div(10, n - 3)}
      else
        {:error, "small"}
      end
    rescue
      ArithmeticError -> {:error, "zero"}
    after
      IO.puts("checked")
    end
  end

  def thrown(n) do
    try do
      if n == 0 do throw(:none) end
      {:ok, n * 2}
    catch
      :none -> {:error, "nothing"}
    end
  end

  def quiet(list) do
    length(list)
    list
    :done
  end

  def parse(text) do
    try do
      {:ok, String.to_integer(text)}
    rescue
      e in ArgumentError -> {:error, e.message}
    end
  end

  def half(n) do
    try do
      {:ok, 10 / n}
    rescue
      e -> {:error, e}
    end
  end

  def main() do
    IO.inspect(parse("12"))
    IO.inspect(parse("x"))
    IO.inspect(half(4))
    try do
      1 / 0
    rescue
      ArithmeticError -> IO.puts("div")
    end
    :ok
    IO.inspect(fetch(%{a: 1}, :a))
    IO.inspect(fetch(%{a: 1}, :b))
    IO.inspect(safe(1))
    IO.inspect(safe(3))
    IO.inspect(safe(5))
    IO.inspect(thrown(0))
    IO.inspect(thrown(4))
    IO.inspect(quiet([1, 2]))
    x = 5
    x
    x + 1
    "text"
    {x, 1}
    [x]
    %{a: x}
    x > 2
    if x > 2 do
      x * 2
      IO.puts("big")
    end
    case safe(4) do
      {:ok, v} -> IO.puts(v)
      {:error, why} -> IO.puts(why)
    end
    try do
      String.to_integer("zz")
      1 / 0
    rescue
      ArgumentError -> IO.puts("arg")
    end
    IO.puts("end")
  end
end

TryTails.main()
