defmodule ArmsBuilt do
  def find(xs, n) do
    if n in xs do [n] else :none end
  end

  def say(:none), do: "none"
  def say(l) when is_list(l), do: "found " <> Integer.to_string(length(l))

  def pick(n) do
    case n do
      0 -> :zero
      1 -> [1]
      _ -> {n, n}
    end
  end

  def safe(text) do
    try do
      [String.to_integer(text)]
    rescue
      _ in ArgumentError -> :none
    end
  end

  def main do
    # A function that gives a list here and an atom there.
    IO.inspect(find([1, 2], 2))
    IO.inspect(find([1, 2], 3))
    IO.puts(say(find([1, 2], 2)))
    IO.puts(say(find([1, 2], 3)))
    IO.inspect(Enum.map([0, 1, 2], &pick/1))
    IO.inspect({safe("700"), safe("z")})
    # Bound to a name, of an if, a case and a cond.
    x = if length([1]) > 0 do {1, 2} else "none" end
    IO.inspect(x)
    IO.inspect(is_tuple(x))
    y = case length([1]) do
      1 -> %{a: 1}
      2 -> 7
      _ -> :none
    end
    IO.inspect(y)
    z = cond do
      length([1]) > 5 -> :big
      true -> [1, 2]
    end
    case z do
      :big -> IO.puts("big")
      l when is_list(l) -> IO.inspect(length(l))
    end
    w = if length([1]) > 0 do [1] else :none end
    IO.inspect(if w == :none do 0 else 1 end)
  end
end

ArmsBuilt.main()
