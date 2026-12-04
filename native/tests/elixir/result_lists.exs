defmodule ResultLists do
  def parse(text) do
    case Integer.parse(text) do
      {n, ""} -> {:ok, n}
      _ -> {:error, "not a number: " <> text}
    end
  end

  def main do
    results = Enum.map(["1", "x", "3"], &parse/1)
    IO.inspect(results)
    IO.inspect({hd(results), Enum.take(results, 1)})
    IO.inspect(Enum.filter(results, fn r -> match?({:ok, _}, r) end))
    IO.inspect(Enum.map(results, fn r -> [r] end))
  end
end

ResultLists.main()
