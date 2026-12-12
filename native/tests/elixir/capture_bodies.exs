# A capture's body is all that follows the &, as Elixir reads it: a bracket
# just after the & is where the body starts, so the operators after it are
# the body's too.
defmodule Main do
  def ap2(x, y), do: x * y

  def main() do
    x = &(&1 * 2) |> ap2(4) |> Integer.to_string()
    IO.puts(x.(3))
    z = &(&1 + 1) == 2
    IO.inspect({z.(1), z.(2)})
    w = &(&1 * 2) + 1
    IO.inspect(w.(5))
    v = &Integer.to_string(&1) |> String.length()
    IO.inspect(v.(1234))
    u = &(&1 <> "!") <> "?"
    IO.inspect(u.("a"))
    IO.inspect(Enum.map([1, 2], &(&1 * 2)))
    IO.inspect(Enum.map([1, 2], &(&1 * 2) + 1))
    IO.inspect(Enum.map([1, 2, 3], &(&1 * 10) |> Integer.to_string()))
    IO.inspect(Enum.filter([1, 2, 3, 4], &(rem(&1, 2)) == 0))
    t = &(&1 + &2) * 10
    IO.inspect(t.(1, 2))
  end
end

Main.main()
