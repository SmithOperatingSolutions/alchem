defmodule Text do
  def word_count(s), do: s |> String.split() |> length()
  def initials(name), do: name |> String.split() |> Enum.map(&String.first/1) |> Enum.join(".")
  def palindrome?(s) do
    clean = s |> String.downcase() |> String.replace(~r/[^a-z]/, "")
    clean == String.reverse(clean)
  end
  def truncate(s, n) when byte_size(s) <= n, do: s
  def truncate(s, n), do: String.slice(s, 0, n) <> "..."
end

defmodule SweepText do
  def main do
    IO.puts(Text.word_count("the quick brown fox"))
    IO.puts(Text.initials("ada mary lovelace"))
    IO.inspect(Text.palindrome?("A man, a plan, a canal: Panama"))
    IO.puts(Text.truncate("hello world", 5))
    IO.puts(Text.truncate("hi", 5))
    IO.inspect(String.pad_leading("7", 3, "0"))
    IO.inspect("a,b;c" |> String.split([",", ";"]))
    IO.inspect(Enum.frequencies(String.graphemes("hello")) |> Enum.sort())
  end
end

SweepText.main()
