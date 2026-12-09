defmodule ShapesTold do
  def kind(xs) when is_list(xs), do: "list of #{length(xs)}"
  def kind(m) when is_map(m), do: "map of #{map_size(m)}"
  def kind({a, b}), do: "pair #{a + b}"
  def kind(n) when is_integer(n) and n > 10, do: "big #{n}"
  def kind(n) when is_integer(n), do: "int #{n}"
  def kind(""), do: "empty text"
  def kind(s) when is_binary(s), do: "text #{s}"

  def first([]), do: :none
  def first([h | _]), do: h
  def first(n) when is_integer(n), do: n

  def told(x) do
    case x do
      [] -> "nothing"
      [h | _] -> "starts #{h}"
      n when is_integer(n) -> "number #{n}"
      s when is_binary(s) -> "says #{s}"
    end
  end

  def only_lists(xs) when is_list(xs), do: length(xs)

  def failing(f) do
    try do
      f.()
      "none"
    rescue
      ArgumentError -> "ArgumentError"
      BadMapError -> "BadMapError"
      FunctionClauseError -> "FunctionClauseError"
    end
  end

  def take() do
    receive do
      m -> m
    end
  end

  def main do
    IO.puts(kind([1, 2, 3]))
    IO.puts(kind(%{"a" => 1}))
    IO.puts(kind({4, 5}))
    IO.puts(kind(7))
    IO.puts(kind(70))
    IO.puts(kind(""))
    IO.puts(kind("four"))
    IO.inspect(first([]))
    IO.inspect(first([9, 8]))
    IO.inspect(first(3))
    IO.puts(told([]))
    IO.puts(told([5]))
    IO.puts(told(6))
    IO.puts(told("hi"))

    me = self()
    send(me, [1, 2])
    send(me, 5)
    send(me, "word")
    send(me, %{"k" => 2})
    a = receive do
      m -> m
    end
    IO.puts(kind(a))
    IO.inspect(hd(a) + length(a))
    IO.inspect(Enum.sum(a))
    IO.inspect(Enum.at(a, 1))
    IO.inspect(a ++ [3])
    b = receive do
      m -> m
    end
    IO.puts(kind(b))
    IO.inspect(b * 2 + 1)
    IO.inspect(b > 3)
    c = receive do
      m -> m
    end
    IO.puts(kind(c))
    IO.puts(c <> "s")
    IO.inspect(String.length(c))
    d = receive do
      m -> m
    end
    IO.puts(kind(d))
    IO.inspect(map_size(d))
    IO.inspect(Map.get(d, "k"))
    IO.inspect(a != d)

    send(me, 9)
    e = take()
    IO.puts(failing(fn -> only_lists(e) == 0 end))
    IO.puts(failing(fn -> hd(e) == 0 end))
    IO.puts(failing(fn -> map_size(e) == 0 end))
    IO.puts(failing(fn -> kind(e) == "" end))
    IO.inspect(e)

    pick = fn
      x when is_list(x) -> "a list"
      x when is_integer(x) -> "an integer"
      _ -> "something else"
    end
    send(me, [0])
    send(me, 1)
    send(me, "two")
    IO.puts(pick.(take()))
    IO.puts(pick.(take()))
    IO.puts(pick.(take()))

    send(me, {:pair, 1, 2})
    send(me, [7])
    shown = case take() do
      {:pair, x, y} -> "pair of #{x} and #{y}"
      l when is_list(l) -> "list"
      _ -> "other"
    end
    IO.puts(shown)
    again = case take() do
      {:pair, _, _} -> "pair"
      [only] -> "one #{only}"
      _ -> "other"
    end
    IO.puts(again)
  end
end

ShapesTold.main()
