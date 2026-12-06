defmodule Words2 do
  def capitalize_all(s), do: s |> String.split() |> Enum.map(&String.capitalize/1) |> Enum.join(" ")
  def palindrome?(s) do
    clean = s |> String.downcase() |> String.replace(~r/[^a-z]/, "")
    clean == String.reverse(clean)
  end
  def vowels(s), do: s |> String.graphemes() |> Enum.count(&(&1 in ~w(a e i o u)))
end

defmodule Sweep13Words do
  def main do
    IO.puts(Words2.capitalize_all("hello big world"))
    IO.inspect(Words2.palindrome?("A man, a plan, a canal: Panama"))
    IO.inspect(Words2.vowels("programming"))
  end
end

Sweep13Words.main()
