# Atoms and keyword keys written in the source as Elixir reads them: a name
# (with @ anywhere, ? or ! at its end, a capital first), a name beyond ASCII
# of one script (or runs of one between _), read in normalization form C
# and with the micro sign taken for mu, an operator, and anything between
# quote marks. Each is printed as Elixir prints it.
defmodule Main do
  def kind(:é), do: "e acute"
  def kind(:+), do: "plus"
  def kind(:<<>>), do: "bits"
  def kind(:a@b), do: "at"
  def kind(_), do: "other"

  def main() do
    IO.inspect([:plain, :snake_case, :ends?, :ends!, :a@b, :at@, :_, :_1, :Upper, :Up@per?, :"a b", :"", :"a-b"])
    IO.inspect([:é, :über, :ü?, :Ärger, :Éa, :ω, :αβγ, :日本, :日本_test, :привет, :москва_city, :ω_a, :한국어, :ñandú, :straße, :é@])
    IO.inspect([:+, :-, :*, :/, :<, :>, :!, :^, :@, :&, :|, :=, :., :%, :\\])
    IO.inspect([:===, :!==, :==, :!=, :<=, :>=, :&&, :||, :<>, :++, :--, :**, :<-, :->, :|>, :=~])
    IO.inspect([:<<<, :>>>, :<<~, :~>>, :<~, :~>, :<~>, :<|>, :+++, :---, :&&&, :|||, :^^^, :~~~])
    IO.inspect([:.., :..., :..//, :{}, :%{}, :<<>>, :"::", :"//", :"=>", :"[]"])
    IO.inspect([:not, :and, :or, :in, :when, :fn, :do, :end, :__MODULE__, :nil, :true, :false])
    IO.inspect([plain: 1, ends?: 2, a@b: 3, Upper: 4, é: 5, Ärger: 6, ω: 7, 日本: 8, привет: 9, é@: 10])
    IO.inspect([+: 1, -: 2, *: 3, /: 4, ==: 5, !=: 6, <>: 7, ++: 8, |>: 9, ->: 10, <-: 11, &&: 12, ||: 13])
    IO.inspect([<<>>: 1, %{}: 2, {}: 3, %: 4, ..: 5, ...: 6, ..//: 7, =: 8, \\: 9, &: 10, @: 11, ^: 12, !: 13, |: 14])
    IO.inspect([<|>: 1, ^^^: 2, ~~~: 3, "a b": 4, "::": 5, in: 6, when: 7, not: 8, fn: 9, end: 10, nil: 11])
    IO.inspect(%{é: 1})
    IO.inspect(%{+: 1})
    IO.inspect(%{a@b: 1})
    m = %{é: 1, ü: 2}
    IO.inspect({m[:é], Map.fetch!(m, :é), Map.get(m, :ü)})
    k = [é: 1, +: 2, <<>>: 3]
    IO.inspect({k[:é], k[:+], Keyword.get(k, :<<>>)})
    IO.inspect(Enum.map([:é, :+, :<<>>, :a@b, :z], &kind/1))
    # Read in normalization form C: e and a combining acute are é, as are
    # the keys; the micro sign is mu.
    IO.inspect(:é == :"é")
    IO.inspect(:é == :é)
    IO.inspect([é: 1] == [é: 1])
    IO.inspect(Atom.to_string(:é) |> String.to_charlist())
    IO.inspect(:µ)
    IO.inspect(:µ == :μ)
    IO.inspect(Atom.to_string(:aµ) |> String.to_charlist())
    IO.inspect([µ: 1])
    IO.inspect({Atom.to_string(:é), Atom.to_string(:+), Atom.to_string(:a@b), Atom.to_string(:"a b")})
    IO.inspect({is_atom(:é), is_atom(:<<>>), Enum.sort([:z, :é, :a, :+])})
    IO.inspect(String.to_atom("é") == :é)
    IO.inspect(:"é" == :é and :"+" == :+ and :"<<>>" == :<<>>)
    IO.inspect({:a, :<<>>})
    IO.inspect([:+,:-])
  end
end
Main.main()
