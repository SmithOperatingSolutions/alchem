defmodule UntypedGeneric do
  def show(x), do: IO.inspect(x)
  def wrap(x), do: [x]
  def pair(a, b), do: {b, a}

  def main do
    show(1)
    show("one")
    IO.inspect(wrap(2))
    IO.inspect(wrap(:two))
    IO.inspect(pair(1, "x"))
    IO.inspect(pair("y", 2.5))
  end
end

UntypedGeneric.main()
