defmodule Holder do
  defstruct [:items]
end

defmodule InspectByValueOptions do
  # The same lists with inspect's options, in structs, texts and the
  # messages of failures, and what a tag and its value take of limit:.
  @type expr :: {:num, integer} | {:list, list(expr)} | :none

  @spec tree(integer) :: expr
  def tree(0), do: {:num, 0}
  def tree(n), do: {:list, [tree(n - 1), {:num, n}]}

  def none(n), do: Enum.map(1..n, fn i -> {Map.get(%{0 => 1}, i), i * 1_000_000_000} end)
  def fetched(keys), do: Enum.map(keys, fn k -> {Map.fetch(%{a: 1}, k), 97} end)
  def message(f), do: (try do f.() rescue e -> Exception.message(e) end)

  def options() do
    IO.inspect(none(2), label: "pairs")
    IO.inspect(none(4))
    IO.inspect(none(6))
    IO.inspect(none(2), width: 20)
    IO.puts(inspect(none(2), pretty: true, width: 20))
    IO.puts(inspect(none(6)))
    IO.puts(inspect(none(2), limit: 1))
    IO.puts(inspect(none(2), limit: 0))
    IO.puts(inspect(none(3), limit: :infinity))
    IO.puts(inspect(fetched([:b, :c]), base: :hex))
    IO.puts(inspect([{nil, [97, 98]}], charlists: :as_lists))
    IO.puts(inspect([{nil, [1, 2]}], charlists: :as_charlists))
    IO.puts(inspect([{nil, [97, 98]}], base: :hex))
    IO.puts(inspect(MapSet.new([97, 98]), charlists: :as_charlists))
    IO.inspect(%Holder{items: none(1)})
    IO.inspect(%Holder{items: none(3)}, width: 30)
    IO.puts("in a text: #{inspect(none(1))}.")
  end

  def steps() do
    last =
      Enum.reduce_while([1, 2, 3], 0, fn n, acc ->
        IO.inspect(if(n > 1, do: {:halt, acc + n}, else: {:cont, acc + n}))
      end)

    IO.inspect(last)
  end

  def limits() do
    for n <- 0..9 do
      IO.puts(inspect(tree(2), limit: n))
      IO.puts(inspect([{:ok, 1}, {:error, "bad"}], limit: n))
      IO.puts(inspect({{:ok, 1}, [{{:ok, 2}, 3}]}, limit: n))
      IO.puts(inspect(fetched([:a, :b]), limit: n))
      IO.puts(inspect(fetched([:b, :b]), limit: n))
      IO.puts(inspect(Enum.map([:a, :b], fn k -> Map.fetch(%{a: 1}, k) end), limit: n))
    end
  end

  def messages() do
    IO.puts(message(fn -> raise ArgumentError, "bad #{inspect(none(1))}" end))
    IO.puts(message(fn -> inspect(Map.fetch!(%{"k" => none(1)}, "z")) end))
    IO.puts(message(fn -> inspect(Map.fetch!(%{"k" => none(6)}, "z")) end))
    IO.puts(message(fn -> inspect(Keyword.fetch!([{nil, 1}], :a)) end))
    IO.puts(message(fn -> case {none(1), 1} do {_, 2} -> "two" end end))
    IO.puts(message(fn -> case none(2) do [] -> "none" end end))
    IO.puts(message(fn -> case fetched([:b]) do [] -> "none" end end))
  end

  def main() do
    options()
    steps()
    limits()
    messages()
  end
end

InspectByValueOptions.main()
