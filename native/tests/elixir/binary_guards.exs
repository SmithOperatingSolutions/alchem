defmodule BinaryGuards do
  # Guards of heads and arms that take a binary apart: characters' codes,
  # in, not in, brackets, and guards of several lines.
  def lex(<<>>, acc), do: Enum.reverse(acc)
  def lex(<<c, rest::binary>>, acc) when c in ?0..?9, do: number(rest, c - ?0, acc)
  def lex(<<c, rest::binary>>, acc) when c >= ?a and c <= ?z, do: word(rest, <<c>>, acc)
  def lex(<<c, rest::binary>>, acc) when c in [?\s, ?\n, ?,], do: lex(rest, acc)
  def lex(<<c, rest::binary>>, acc) when (c == ?+ or c == ?-) and rest != "", do: lex(rest, ["op#{c}" | acc])

  def lex(<<c, rest::binary>>, acc)
      when c == ?* or
             c == ?/ do
    lex(rest, ["times#{c}" | acc])
  end

  def lex(<<c, _::binary>>, acc), do: Enum.reverse(["bad#{c}" | acc])

  defp number(<<c, rest::binary>>, n, acc) when c in ?0..?9, do: number(rest, n * 10 + c - ?0, acc)
  defp number(rest, n, acc), do: lex(rest, ["n#{n}" | acc])

  defp word(<<c, rest::binary>>, w, acc) when c in ?a..?z or c in ?0..?9 or c == ?_, do: word(rest, w <> <<c>>, acc)
  defp word(rest, w, acc), do: lex(rest, [w | acc])

  def kind(<<c::utf8, _::binary>>, n) when c not in ?0..?9 and n > 0, do: "other"
  def kind(<<c::utf8, _::binary>>, _) when not (c in 48..52), do: "high"
  def kind(<<c, d, _::binary>>, _) when c == d or (c + 1 == d and d in ?1..?9), do: "run"
  def kind(<<c, _::binary>>, n) when ((c > n)), do: "low"
  def kind(_, _), do: "none"

  def first({<<c, rest::binary>>, n}) when c in ?a..?z, do: {c, byte_size(rest) + n}
  def first({_, n}), do: {0, n}

  def arm(text) do
    case text do
      <<c, rest::binary>> when c in ?A..?Z and rest != "" -> {"upper", rest}
      <<c, rest::binary>> when c in [?!, ??] -> {"mark", rest}
      _ -> {"none", text}
    end
  end

  def main() do
    IO.inspect(lex("12 + ab_3,x*7/z", []))
    IO.inspect(lex("4+", []))
    IO.inspect(lex("9;", []))
    IO.inspect(for {t, n} <- [{"x", 1}, {"é", 0}, {"7", 0}, {"00", 0}, {"12", 0}, {"13", 0}, {"13", 99}, {"", 0}], do: kind(t, n))
    IO.inspect({first({"abc", 1}), first({"Abc", 1}), first({"", 5})})
    IO.inspect({arm("Hi"), arm("H"), arm("?x"), arm("")})
  end
end

BinaryGuards.main()
