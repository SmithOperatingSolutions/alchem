defmodule KeywordAsked do
  # Keyword.keyword?: whether a value is a list of pairs whose first values
  # are atoms.
  @defaults [port: 4000, host: "localhost"]

  def options(opts) do
    if Keyword.keyword?(opts), do: Keyword.keys(opts), else: []
  end

  def named(pairs), do: Keyword.keyword?(pairs)

  def main do
    IO.inspect(Keyword.keyword?([a: 1, b: 2]))
    IO.inspect(Keyword.keyword?([]))
    IO.inspect(Keyword.keyword?([{:a, 1}, {:b, "x"}]))
    IO.inspect(Keyword.keyword?(@defaults))
    IO.inspect(Keyword.keyword?([true: 1, false: 2]))
    IO.inspect(Keyword.keyword?([1, 2]))
    IO.inspect(Keyword.keyword?([{"a", 1}]))
    IO.inspect(Keyword.keyword?([{1, :a}]))
    IO.inspect(Keyword.keyword?([{:a, 1, 2}]))
    IO.inspect(Keyword.keyword?(%{a: 1}))
    IO.inspect(Keyword.keyword?("a"))
    IO.inspect(Keyword.keyword?(:a))
    IO.inspect(Keyword.keyword?({:a, 1}))
    IO.inspect(Keyword.keyword?(3))
    IO.inspect(options(size: 3, depth: 2))
    IO.inspect(named([{"k", 1}]))
    list = Enum.map([:x, :y], fn k -> {k, 1} end)
    IO.inspect({Keyword.keyword?(list), Keyword.keyword?(Enum.map(list, fn {k, v} -> {v, k} end))})
    IO.puts(if Keyword.keyword?(list) and not Keyword.keyword?("no"), do: "both", else: "not both")
  end
end

KeywordAsked.main()
