defmodule Words do
  def anagrams?(a, b), do: normalize(a) == normalize(b)
  defp normalize(s), do: s |> String.downcase() |> String.replace(" ", "") |> String.graphemes() |> Enum.sort()
  def longest(words), do: Enum.max_by(words, &String.length/1)
  def acronym(phrase), do: phrase |> String.split() |> Enum.map_join(&String.upcase(String.first(&1)))
end

defmodule SweepAnagrams do
  def main do
    IO.inspect(Words.anagrams?("Listen", "Silent"))
    IO.inspect(Words.anagrams?("abc", "abd"))
    IO.puts(Words.longest(~w(a abc ab)))
    IO.puts(Words.acronym("portable network graphics"))
  end
end

SweepAnagrams.main()
