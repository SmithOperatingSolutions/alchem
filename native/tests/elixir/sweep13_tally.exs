defmodule Tally2 do
  def count_words(lines) do
    for line <- lines, word <- String.split(line), reduce: %{} do
      acc -> Map.update(acc, String.downcase(word), 1, &(&1 + 1))
    end
  end
end

defmodule Sweep13Tally do
  def main do
    c = Tally2.count_words(["The cat", "the dog", "A cat"])
    IO.inspect(Enum.sort(c))
  end
end

Sweep13Tally.main()
