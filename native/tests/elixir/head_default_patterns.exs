defmodule HeadDefaultPatterns do
  # A head gives a default, and the first clause matches a value where the
  # default's parameter stands: a number, a list, a text, an atom, a
  # boolean, a tuple.
  def count(n, k \\ 0)
  def count(n, 0), do: n
  def count(n, k), do: n + k

  def onto(n, xs \\ [])
  def onto(n, []), do: [n]
  def onto(n, [h | t]), do: [n, h | t]

  def first(xs \\ [], fallback \\ -1)
  def first([h | _], _), do: h
  def first([], fallback), do: fallback

  def said(name, greeting \\ "hi")
  def said(name, "hi"), do: "hi there, " <> name
  def said(name, greeting), do: greeting <> ", " <> name

  def flag(n, on \\ false)
  def flag(n, true), do: n * 2
  def flag(n, false), do: n

  def kind(n, k \\ :plain)
  def kind(n, :plain), do: n
  def kind(n, :neg), do: -n

  def pair(n, p \\ {1, 2})
  def pair(n, {a, b}), do: n + a + b

  # Several defaults, the first clause naming one and matching the other.
  def two(a, b \\ 1, c \\ 2)
  def two(a, 1, c), do: a + c
  def two(a, b, c), do: a * b * c

  # A guard on the clause that matches the value.
  def guarded(n, k \\ 0)
  def guarded(n, 0) when n > 10, do: :big
  def guarded(_, _), do: :small

  # A private function's head.
  defp hidden(n, k \\ 3)
  defp hidden(n, 3), do: n * 3
  defp hidden(n, k), do: n - k
  def shown(n), do: hidden(n)
  def shown(n, k), do: hidden(n, k)

  # With its types written.
  @spec typed(integer(), integer()) :: integer()
  def typed(n, k \\ 5)
  def typed(n, 5), do: n
  def typed(n, k), do: n + k

  # A function that calls itself with and without the argument.
  def down(n, acc \\ [])
  def down(0, []), do: [:none]
  def down(0, acc), do: acc
  def down(n, acc), do: down(n - 1, [n | acc])

  def main do
    IO.inspect({count(1), count(1, 0), count(1, 2)})
    IO.inspect({onto(1), onto(1, []), onto(1, [2, 3])})
    IO.inspect({first(), first([7]), first([], 9), first([4], 9)})
    IO.inspect({said("ann"), said("ann", "hi"), said("ann", "hello")})
    IO.inspect({flag(3), flag(3, true), flag(3, false)})
    IO.inspect({kind(3), kind(3, :plain), kind(3, :neg)})
    IO.inspect({pair(1), pair(1, {10, 20})})
    IO.inspect({two(5), two(5, 1), two(5, 3), two(5, 1, 7), two(5, 3, 7)})
    IO.inspect({guarded(11), guarded(1), guarded(11, 0), guarded(11, 1)})
    IO.inspect({shown(2), shown(2, 3), shown(2, 1)})
    IO.inspect({typed(1), typed(1, 5), typed(1, 6)})
    IO.inspect({down(0), down(3), down(2, [9])})
    IO.inspect(Enum.map([1, 2], &count/1))
    IO.inspect(Enum.map([1, 2], &count(&1, 5)))
  end
end

HeadDefaultPatterns.main()
