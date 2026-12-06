defmodule Words do
  def top(text, n) do
    text
    |> String.downcase()
    |> String.split(~r/[^a-z]+/, trim: true)
    |> Enum.frequencies()
    |> Enum.sort_by(fn {w, c} -> {-c, w} end)
    |> Enum.take(n)
  end
end

defmodule Sweep11Words do
  def main do
    IO.inspect(Words.top("The cat and the hat. The cat sat!", 3))
  end
end

Sweep11Words.main()
