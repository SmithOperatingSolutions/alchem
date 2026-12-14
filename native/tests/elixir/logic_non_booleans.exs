# and, or and not as Elixir's: a boolean on the left of and and or (the
# right side given as it is), true and false being atoms; any other value
# on the left raises BadBooleanError, and not of one ArgumentError. In a
# guard such a raise is the clause not taken.
defmodule Main do
  def f(x) when is_atom(x) and x, do: :yes
  def f(_), do: :no

  def g(x) when x or is_integer(x), do: :g
  def g(_), do: :other

  def h(x) when not x, do: :negated
  def h(_), do: :kept

  def attempt(run) do
    try do
      IO.inspect(run.())
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
  end

  def main() do
    IO.inspect(true and :a)
    IO.inspect(false or 5)
    IO.inspect(false and :a)
    IO.inspect(true or "s")
    t = String.to_atom("true")
    IO.inspect(t and :ok)
    IO.inspect(t or :never)
    IO.inspect(not t)
    fa = String.to_atom("false")
    IO.inspect(fa or 7)
    IO.inspect(not fa)
    attempt(fn -> :a and true end)
    attempt(fn -> :a or false end)
    attempt(fn -> not :a end)
    attempt(fn -> String.to_atom("x") and 1 end)
    attempt(fn -> 1 and true end)
    attempt(fn -> "s" or false end)
    attempt(fn -> [1, 2] and true end)
    attempt(fn -> not 3 end)
    IO.inspect({f(true), f(false), f(:a), f(1)})
    IO.inspect({g(true), g(false), g(:a), g(1)})
    IO.inspect({h(:a), h(nil), h(fa), h(t)})
  end
end

Main.main()
