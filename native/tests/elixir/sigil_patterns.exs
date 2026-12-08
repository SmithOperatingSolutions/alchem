defmodule SigilPatterns do
  def kind(s) do
    case s do
      ~s(abc) -> :abc
      ~S(a\b) -> :raw
      "x" <> _ -> :x
      _ -> :other
    end
  end

  def letters(cs) do
    case cs do
      ~c(ab) -> :ab
      _ -> :neither
    end
  end

  def words(ws) do
    case ws do
      ~w(one two) -> :words
      _ -> :neither
    end
  end

  def sigil_t(text, modifiers), do: {text, modifiers}

  def main do
    IO.inspect(Enum.map(["abc", "a\\b", "xy", "q"], &kind/1))
    IO.inspect(Enum.map([[97, 98], [99]], &letters/1))
    IO.inspect(Enum.map([["one", "two"], ["three"]], &words/1))
    n = 1
    IO.inspect(~t(a\#{n}b))
    IO.inspect(~t(a#{n}b\n)up)
    IO.inspect(~t(close\)d))
  end
end

SigilPatterns.main()
