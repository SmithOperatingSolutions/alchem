# An if or a case whose branches give values of two plain types, written
# inside a tuple, a list or a map rather than bound to a name first.
defmodule Main do
  def pick(x, c, n) do
    IO.inspect({if(x, do: x, else: 5), 1})
    IO.inspect([if(c, do: :a, else: 1)])
    IO.inspect(%{k: if(c, do: :a, else: 1)})
    IO.inspect({case n do
      0 -> "zero"
      1 -> :one
      _ -> n * 1.5
    end, n})
    IO.inspect([if(c, do: "yes", else: 2.5), if(c, do: 1, else: :no)])
    IO.inspect(Enum.map([1, 2, 3], fn i -> {i, if(rem(i, 2) == 0, do: :even, else: i)} end))
    IO.inspect(%{"k" => if(c, do: 1, else: "one"), "j" => if(c, do: "two", else: 2)})
    IO.inspect({if(c, do: :a, else: true), if(c, do: 1, else: 2)})
  end

  def main() do
    pick(:z, true, 0)
    pick(nil, false, 1)
    pick(nil, true, 2)
  end
end

Main.main()
