# if(c, do: a, else: b) and unless whose branches give values of two plain
# types, an atom here and a number there: one or the other, as Elixir's.
defmodule Main do
  def main() do
    for x <- [false, nil, true, :ok] do
      a = if(x, do: x, else: 5)
      b = unless(x, do: "none", else: x)
      c = if(x, do: 1.5, else: :off)
      IO.inspect(a)
      IO.inspect(b)
      IO.inspect(c)
    end
    for n <- [0, 1] do
      IO.inspect(if(n > 0, do: :a, else: 5))
      IO.inspect(if(n > 0, do: "s", else: 5 ))
      v = if n > 0, do: :yes, else: 0
      IO.inspect(v)
    end
  end
end
Main.main()
