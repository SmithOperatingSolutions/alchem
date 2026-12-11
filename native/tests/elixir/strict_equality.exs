defmodule StrictEquality do
  # === and !== beside == and !=: an integer is never a float.
  def kind(x) when x === 0, do: :zero
  def kind(x) when x !== 1, do: :other
  def kind(_), do: :one

  def exactly(list, value), do: Enum.filter(list, fn x -> x === value end)

  def main do
    whole = 1
    real = 1.0
    IO.inspect({whole == real, whole === real, whole != real, whole !== real})
    IO.inspect({whole === 1, real === 1.0, "a" === "a", :a !== :b, [1, 2] === [1, 2]})
    IO.inspect(Enum.map([0, 1, 2], &kind/1))
    IO.inspect(exactly([1, 2, 2, 3], 2))
    IO.inspect(Enum.filter([1, 2.0, 3], fn x -> x === 2.0 end))
    IO.inspect(Enum.filter([1, 2.0, 3], fn x -> x === 2 end))
    IO.inspect(Enum.filter([1, 2.0, 3], fn x -> x == 2 end))
    IO.inspect(Enum.reject([1, 2.0, 3], fn x -> x !== 3 end))
    zero = 0.0
    minus = -0.0
    IO.inspect({zero == minus, zero === minus, zero !== minus})
    IO.puts("#{whole === 1} #{whole !== 1} #{real === 1.0 and whole !== 2}")
    IO.puts(if whole === 1 and real !== 2.0, do: "both", else: "no")
  end
end

StrictEquality.main()
