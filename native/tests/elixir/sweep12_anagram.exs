defmodule Anagram do
  def key(word), do: word |> String.downcase() |> String.graphemes() |> Enum.sort() |> Enum.join()
  def groups(words), do: words |> Enum.group_by(&key/1) |> Map.values() |> Enum.filter(&(length(&1) > 1)) |> Enum.sort()
end

defmodule Sweep12Anagram do
  def main do
    IO.inspect(Anagram.groups(["listen", "silent", "enlist", "google", "banana", "inlets"]))
  end
end

Sweep12Anagram.main()
