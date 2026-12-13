# A name bound to {:ok, value} on one way and {:error, reason} on another,
# from an if, a case, a try or a with, and read with case or with.
defmodule Main do
  def sign(n) do
    r = if n > 0 do {:ok, n} else {:error, "not positive"} end
    r
  end

  def parse(s) do
    r = try do {:ok, String.to_integer(s)} rescue e -> {:error, e} end
    case r do
      {:ok, v} -> "number " <> Integer.to_string(v)
      {:error, e} -> "failed: " <> Exception.message(e)
    end
  end

  def pick(k) do
    found =
      case k do
        :a -> {:ok, 1.5}
        :b -> {:ok, 2.5}
        _ -> {:error, :unknown}
      end

    found
  end

  def both(x, y) do
    with {:ok, a} <- sign(x), {:ok, b} <- sign(y) do
      a + b
    else
      {:error, why} -> why
    end
  end

  def main() do
    IO.inspect(sign(3))
    IO.inspect(sign(-3))
    IO.puts(parse("12"))
    IO.puts(parse("zz"))
    IO.inspect(pick(:a))
    IO.inspect(pick(:z))
    results = [sign(1), sign(0), sign(5)]
    IO.inspect(results)
    IO.inspect(Enum.count(results, fn r -> match?({:ok, _}, r) end))
    IO.inspect(both(1, 2))
    IO.inspect(both(1, -2))
    r = sign(4)

    case r do
      {:ok, v} -> IO.inspect(v * 2)
      {:error, why} -> IO.puts(why)
    end
  end
end

Main.main()
