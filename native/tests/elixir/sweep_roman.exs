defmodule Roman do
  @numerals [{1000, "M"}, {900, "CM"}, {500, "D"}, {400, "CD"}, {100, "C"}, {90, "XC"}, {50, "L"}, {40, "XL"}, {10, "X"}, {9, "IX"}, {5, "V"}, {4, "IV"}, {1, "I"}]
  def encode(n), do: encode(n, @numerals, "")
  defp encode(0, _, acc), do: acc
  defp encode(n, [{value, glyph} | rest] = numerals, acc) do
    if n >= value, do: encode(n - value, numerals, acc <> glyph), else: encode(n, rest, acc)
  end
end

defmodule SweepRoman do
  def main do
    IO.puts(Roman.encode(1994))
    IO.puts(Roman.encode(4))
    IO.inspect(Enum.map([1, 9, 14, 40], &Roman.encode/1))
  end
end

SweepRoman.main()
