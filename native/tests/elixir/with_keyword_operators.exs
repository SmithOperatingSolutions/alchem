# A with written on one line, with ..., do: value, else: (arms), whose
# value or arms hold the operators the compiler is given otherwise:
# || and && of values that may be nil, !, not, and, or and comparisons.
defmodule Main do
  def pick(m, n) do
    v = with y <- m, do: y || n
    v
  end

  def nothing(), do: nil

  def both(t, u) do
    with {:ok, a} <- t, {:ok, b} <- u, do: a && b
  end

  def code(r) do
    with {:ok, v} <- r, do: v > 0, else: ({:error, n} -> n > 3 || n < 0; _ -> false)
  end

  def named(r) do
    with {:ok, v} <- r, do: v || :none, else: (_ -> :err)
  end

  def main() do
    IO.inspect(pick(nil, 3))
    IO.inspect(pick(2, 3))
    IO.inspect(with x <- nothing(), do: x || :none)
    IO.inspect(both({:ok, :x}, {:ok, nil}))
    IO.inspect(both({:ok, nil}, {:ok, :y}))
    IO.inspect(both({:ok, :x}, {:ok, :y}))
    f = fn m -> with y <- m, do: y > 1 || y < -1 end
    IO.inspect(f.(5))
    IO.inspect(f.(0))
    IO.inspect(with x <- 4, do: not (x > 3))
    IO.inspect(with x <- [1], do: length(x) > 0 and hd(x) == 1)
    IO.inspect(with x <- f.(0), do: !x)
    IO.inspect(code({:ok, 7}))
    IO.inspect(code({:error, -2}))
    IO.inspect(code({:error, 4}))
    IO.inspect(code({:other, 4}))
    IO.inspect(named({:ok, nil}))
    IO.inspect(named({:ok, :a}))
    IO.inspect(named({:error, :a}))
  end
end

Main.main()
