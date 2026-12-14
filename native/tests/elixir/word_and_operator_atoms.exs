# Atoms that are words of the language or operators, as values: Elixir
# reads :do, :end and :fn, and :-, :== and :-> without quotes.
defmodule Main do
  def h(n), do: n - 1; def main(), do: run(h(2))

  def run(n) do
    IO.inspect(n)
    IO.inspect([:do, :end, :fn, :else, :catch, :rescue, :after, :when])
    IO.inspect([:-, :+, :*, :/, :==, :!=, :===, :!==, :<, :>, :<=, :>=])
    IO.inspect([:&&, :||, :!, :<>, :++, :--, :|>, :=~, :.., :<-, :->, :\\, :^, :&, :@])
    IO.inspect({:-, 1})
    IO.inspect(%{op: :==, word: :do})
    x = :end
    IO.inspect(x == :end)
    IO.inspect(Atom.to_string(:fn) <> Atom.to_string(:->))
    IO.inspect(Enum.map([:+, :-], fn op -> if op == :+, do: 1, else: -1 end))
  end
end

Main.main()
