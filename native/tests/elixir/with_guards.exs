defmodule WithGuards do
  def parse(text) do
    with {n, ""} when n >= 0 <- Integer.parse(text) do
      {:ok, n}
    else
      _ -> {:error, text}
    end
  end

  def both(m) do
    with {:ok, x} <- Map.fetch(m, "x"),
         {:ok, y} when y != x <- Map.fetch(m, "y"),
         z when z > 0 <- x + y do
      z
    else
      {:ok, same} -> same * -1
      :error -> 0
      n -> n
    end
  end

  def first(list) do
    with [h | _] when is_binary(h) <- list do
      String.upcase(h)
    else
      [] -> "empty"
      [h | _] -> "#{h}"
    end
  end

  def pos(x) do
    with n when n > 0 <- x do
      n * 2
    end
  end

  def sum(m) do
    with {:ok, a} when a > 0 <- Map.fetch(m, "x"), {:ok, b} <- Map.fetch(m, "y") do
      {:ok, a + b}
    end
  end

  def short(x), do: (with n when n > 1 <- x, do: n + 1)
  def mixed(m) do
    with {:ok, x} <- Map.fetch(m, "x"), 5 <- x do
      1
    else
      :error -> 0
      n -> n
    end
  end

  def main do
    IO.inspect(parse("12"))
    IO.inspect(parse("-3"))
    IO.inspect(parse("x"))
    IO.inspect(both(%{"x" => 1, "y" => 2}))
    IO.inspect(both(%{"x" => 1, "y" => 1}))
    IO.inspect(both(%{"y" => 1}))
    IO.inspect(both(%{"x" => -5, "y" => 2}))
    IO.puts(first(["a"]))
    IO.puts(first([]))
    IO.inspect(pos(3))
    IO.inspect(pos(-3))
    IO.inspect(sum(%{"x" => 1, "y" => 2}))
    IO.inspect(sum(%{"x" => 0, "y" => 2}))
    IO.inspect(sum(%{"x" => 1}))
    IO.inspect(short(5))
    IO.inspect(short(0))
    IO.inspect(mixed(%{"x" => 5}))
    IO.inspect(mixed(%{"x" => 7}))
    IO.inspect(mixed(%{"y" => 7}))
  end
end

WithGuards.main()
