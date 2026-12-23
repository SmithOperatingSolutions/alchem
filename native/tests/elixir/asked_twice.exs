# Expressions the checker types more than once: as an operand to choose the
# operator's form and again where they stand, for an integer and for a float,
# for a value and for one that may be nil, of a name bound again in between.
# What it remembers of the first time has to be right for the second.
defmodule Main do
  def f(x), do: x + 1
  def g(x), do: x * 1.5
  def find(l, k), do: Enum.find(l, fn x -> x == k end)
  def named(l, k), do: Enum.find(l, fn x -> x == k end)
  def text(x), do: "#{x}"
  def down(0), do: []
  def down(n), do: [n | down(n - 1)]
  def pick(0), do: :none
  def pick(n), do: {:some, n}
  def big(x), do: if(x > 1, do: raise("big"), else: x)
  def held(x) when x + x > 4 and x * x < 100, do: x + x + x * x
  def held(x) when is_integer(x), do: -x - x

  def numbers() do
    IO.inspect(f(1) + g(2.0))
    IO.inspect(g(2.0) + f(1) + 2)
    IO.inspect((f(1) + f(2)) / 2 + g(1.0))
    IO.inspect(max(f(1) + f(2), g(3.0)))
    IO.inspect([f(1) + f(1), g(1.0)])
    IO.inspect(f(1) + f(2) == 5.0)
    IO.inspect(f(1) + f(2) === 5.0)
    IO.inspect((f(1) + f(2)) * (f(1) + f(2)) - 0.5)
    IO.inspect(123456789012345678901234567890 + f(3) + f(2))
    IO.inspect(f(3) + 123456789012345678901234567890 * f(2) - f(1))
  end

  def bound_again() do
    x = 1
    IO.inspect(f(x) + f(x))
    x = f(x) + f(x)
    IO.inspect(x + f(x))
    x = "a#{x}"
    IO.inspect(x <> x)
    x = if x == "a4", do: 2.5, else: 0.5
    IO.inspect(x + x)

    IO.inspect(
      Enum.map([1, 2], fn x ->
        Enum.map(["a"], fn x -> x <> "#{f(1) + f(2)}" end) ++ ["#{f(x) + f(x)}"]
      end)
    )

    IO.inspect(for x <- [1, 2], y <- [1.5], do: f(x) + f(x) + y)
    IO.inspect(Enum.reduce([1, 2, 3], 0, fn x, acc -> f(x) + f(acc) + acc end))

    IO.inspect(
      case f(1) + f(1) do
        x when x > 3 -> f(x) + f(x)
        x -> x
      end
    )

    IO.inspect(Enum.map([1, 3, 20], &held/1), charlists: :as_lists)
  end

  def maybe() do
    IO.inspect((find([1, 2], 2) || 0) + (find([1, 2], 5) || 0))
    IO.inspect(find([1, 2], 2) == nil)
    IO.inspect(find([1, 2], 5) == nil and find([1, 2], 1) == 1)
    IO.inspect(named(["a"], "b") || named(["b"], "b") || "none")
    IO.inspect([find([1], 1), nil, find([1], 2)])
    IO.inspect(nil == find([1], 2))
  end

  def empties() do
    IO.inspect([] ++ down(2) ++ [] ++ down(1), charlists: :as_lists)
    IO.inspect(down(0) == [] and [] == down(0))
    IO.inspect((down(2) -- []) -- down(1), charlists: :as_lists)
    IO.inspect([[], down(1), []], charlists: :as_lists)
    IO.inspect({[], down(1)} == {[], [1]})
    IO.inspect(["a" | []] ++ [])
  end

  def nested() do
    IO.inspect(f(f(f(f(f(f(f(f(f(f(f(f(f(f(f(f(0)))))))))))))))))

    IO.inspect(
      0
      |> f()
      |> f()
      |> f()
      |> f()
      |> f()
      |> f()
      |> f()
      |> f()
      |> f()
      |> f()
      |> f()
      |> f()
      |> f()
      |> f()
      |> f()
      |> f()
    )

    IO.inspect(
      f(0) + f(1) + f(2) + f(3) + f(4) + f(5) + f(6) + f(7) + f(8) + f(9) + f(10) + f(11) + f(12) +
        f(13) + f(14) + f(15)
    )

    IO.inspect(max(1 |> f() |> f(), 2 |> f()) + (f(1) |> f()) * 0.5)
    IO.inspect((1 |> f() |> text()) <> (2 |> f() |> text()) <> text(f(1) + f(2)))
    IO.inspect([1, 2] |> Enum.map(&f/1) |> Enum.map(&(&1 + f(&1))) |> Enum.sum() |> f())
  end

  def shapes() do
    IO.inspect(inspect(pick(0)) <> inspect(pick(1)) <> inspect({pick(0), pick(1)}))
    IO.inspect(pick(0) == :none and pick(1) == {:some, 1})
    IO.inspect([pick(0), pick(1)])
    IO.inspect(if pick(1) == pick(1), do: pick(1), else: pick(0))

    given =
      try do
        big(1) + big(0) + big(2)
      rescue
        e -> Exception.message(e)
      end

    IO.inspect(given)
  end

  def main() do
    numbers()
    bound_again()
    maybe()
    empties()
    nested()
    shapes()
  end
end

Main.main()
