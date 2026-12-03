defmodule BoundPatterns do
  def first({a, _} = pair), do: {a, pair}

  def tagged({:ok, value} = whole), do: "ok #{value} from #{inspect(whole)}"
  def tagged(other), do: "other #{inspect(other)}"

  def main do
    IO.inspect(first({1, 2}))
    IO.puts(tagged({:ok, 5}))
    IO.puts(tagged({:error, 1}))
    case [1, 2, 3] do
      [h | _] = list when h > 0 -> IO.inspect({h, length(list)})
      _ -> IO.puts("none")
    end
  end
end

BoundPatterns.main()
