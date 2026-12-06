defmodule Matcher do
  def classify(value) do
    case value do
      n when is_integer(n) and n < 0 -> "negative integer"
      n when is_integer(n) -> "integer"
      f when is_float(f) -> "float"
      s when is_binary(s) -> "string #{s}"
      a when is_atom(a) -> "atom #{a}"
      [_ | _] -> "list"
      {_, _} -> "pair"
      _ -> "other"
    end
  end
end

defmodule TypeTests do
  def main do
    for v <- [-3, 4, 2.5, "hi", :ok], do: IO.puts(Matcher.classify(v))
    IO.inspect([1, "a", :b])
    for x <- [1, "two"] do
      case x do
        n when is_integer(n) -> IO.puts("int #{n}")
        s -> IO.puts("other #{inspect(s)}")
      end
    end
  end
end

TypeTests.main()
