defmodule Roman do
  @pairs [{1000, "M"}, {900, "CM"}, {500, "D"}, {400, "CD"}, {100, "C"}, {90, "XC"}, {50, "L"}, {40, "XL"}, {10, "X"}, {9, "IX"}, {5, "V"}, {4, "IV"}, {1, "I"}]
  def to_roman(0), do: ""
  def to_roman(n) do
    {v, s} = Enum.find(@pairs, fn {v, _} -> v <= n end)
    s <> to_roman(n - v)
  end
end

defmodule Sweep12Roman do
  def main do
    Enum.each([1, 4, 9, 14, 40, 1994, 2024], fn n -> IO.puts("#{n} = #{Roman.to_roman(n)}") end)
  end
end

Sweep12Roman.main()
