# An arm of a case, cond or fn whose body begins with x in [...] is that
# body, as Elixir reads it; a rescue's e in [A, B] -> still begins an arm.
defmodule Main do
  def kind(l) do
    case l do
      [h | _] -> h in [1, 2]
      [] -> false
    end
  end

  def main() do
    IO.inspect(kind([1, 5]))
    IO.inspect(kind([3]))
    IO.inspect(kind([]))
    x = 4
    r = cond do
      x > 3 -> x in [4, 5]
      true -> false
    end
    IO.inspect(r)
    f = fn
      n when n > 0 -> n in [1, 2, 3]
      _ -> nil
    end
    IO.inspect({f.(2), f.(9), f.(-1)})
    try do
      IO.inspect(Map.fetch!(%{a: 1}, :b))
    rescue
      e in [ArgumentError, KeyError] -> IO.puts("rescued " <> inspect(e.__struct__))
    end
  end
end
Main.main()
