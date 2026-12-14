# a || b of an atom and a number or a string gives one or the other, which
# compares as Elixir's do: by value where both are numbers, else in the
# order of terms (numbers, then atoms, then strings).
defmodule Main do
  def main() do
    for a <- [:x, nil, false] do
      v = a || 5
      w = a || "d"
      IO.inspect({v == 5, v != 5, v > 3, v < 3, v == :x, w == "d", w > "a", v >= 5, v <= 5})
    end
    for n <- [1, 2.0, 3] do
      v = hd([nil, :a]) || n
      IO.inspect({v == 2, v > 1.5, v * 2, hd([nil, :a]) && n})
    end
  end
end
Main.main()
