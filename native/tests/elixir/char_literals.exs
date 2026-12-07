defmodule CharLiterals do
  def kind(?a), do: "the letter a"
  def kind(c) when c == ?\n, do: "a newline"
  def kind(c) when c in [?\s, ?\t], do: "a space"
  def kind(_), do: "something else"

  def main do
    IO.inspect([?a, ?Z, ?0, ?é, ?👩, ?€])
    IO.inspect([?\n, ?\t, ?\s, ?\\, ?\e, ?\0, ?\d, ?\a, ?\b, ?\v, ?\f, ?\r])
    IO.inspect([?", ?', ??, ?(, ?), ?,, ?;, ?:, ?#, ?/, ?~])
    IO.inspect(Enum.map([?a, ?\n, ?\s, ?\t, ?z], &kind/1))
    IO.inspect(Enum.map(~c"hello", fn c -> c - ?a + ?A end))
    IO.inspect(<<?a, ?b, ?c>>)
    IO.inspect(-?a)
    IO.inspect(?a + 1)
    IO.inspect(case ?x do
      ?x -> :matched
      _ -> :missed
    end)
    IO.inspect({URI.char_reserved?(?:), URI.char_unreserved?(?~), URI.char_unescaped?(?\s)})
    IO.inspect(String.to_charlist("hi") == [?h, ?i])
  end
end

CharLiterals.main()
