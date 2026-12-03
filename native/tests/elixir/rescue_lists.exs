defmodule RescueLists do
  def risky(n) do
    case n do
      1 -> div(n, 0)
      2 -> String.to_integer("x")
      3 -> Map.fetch!(%{a: 1}, :b)
      _ -> n
    end
  end

  def main do
    for n <- [1, 2, 3, 4] do
      try do
        IO.inspect(risky(n))
      rescue
        e in [ArithmeticError, ArgumentError] -> IO.puts("known: " <> Exception.message(e))
        [KeyError, MatchError] -> IO.puts("a key")
      end
    end
  end
end

RescueLists.main()
