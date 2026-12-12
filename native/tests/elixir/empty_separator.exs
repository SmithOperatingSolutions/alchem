# String.split at the empty text: Elixir splits between the graphemes,
# with an empty text at each end, written out or given in a name.
defmodule Main do
  def pieces(text, sep), do: String.split(text, sep)

  def main() do
    IO.inspect(String.split("abc", ""))
    IO.inspect(String.split("", ""))
    IO.inspect(String.split("éx", ""))
    IO.inspect(String.split(<<97, 255, 98>>, ""))
    IO.inspect(pieces("ab", ""))
    IO.inspect(pieces("a,b", ","))
    IO.inspect(String.split("abc", "", trim: true))
    IO.inspect(String.split("", "", trim: true))
    IO.inspect(String.split("abc", "", parts: 1))
    IO.inspect(String.split("abc", "", parts: 2))
    IO.inspect(String.split("abc", "", parts: 3))
    IO.inspect(String.split("abc", "", parts: 9))
    IO.inspect(Enum.count(String.split("hello", "")))
  end
end

Main.main()
