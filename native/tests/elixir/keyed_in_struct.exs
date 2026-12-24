defmodule Crate do
  defstruct [:v, :n]
end

defmodule Shelf do
  defstruct crates: [], named: %{}, top: nil
end

defmodule Depot.Bin do
  defstruct [:held]
end

defmodule KeyedInStruct do
  # A struct that holds a map whose keys are of several types, wherever
  # inspect writes it: alone, within a list, a tuple, a map and another
  # struct, labelled, laid out over lines, and in a text.
  def crate(n) do
    %Crate{v: %{:a => n, "b" => 2, 3 => 4}, n: n}
  end

  def may(n) do
    if n > 0 do crate(n) else nil end
  end

  def zero(c) do
    case c do
      %Crate{n: 0} -> :zero
    end
  end

  def main() do
    c = crate(1)
    IO.inspect(c)
    IO.puts(inspect(c))
    IO.inspect(c.v)
    IO.inspect([c, crate(2)])
    IO.inspect({:ok, c})
    IO.inspect(%{k: c})
    IO.inspect(%{1 => c, "two" => crate(2)})
    IO.inspect(c, label: "crate")
    IO.puts("it is #{inspect(c)}")
    IO.inspect(may(1))
    IO.inspect(may(0))
    shelf = %Shelf{crates: [c, crate(2)], named: %{"first" => c}, top: crate(3)}
    IO.inspect(shelf)
    IO.inspect(shelf, width: 40)
    IO.inspect(%Shelf{})
    IO.inspect(%Crate{v: %{}, n: 0})
    c |> IO.inspect() |> Map.get(:n) |> IO.inspect()
    said = try do
      zero(crate(4))
      "taken"
    rescue
      e in CaseClauseError -> Exception.message(e)
    end
    IO.puts(said)
    bin = %Depot.Bin{held: %{1 => "one", :two => 2, "three" => 3.0}}
    IO.inspect(bin)
    IO.inspect([bin], label: "bins")
  end
end

KeyedInStruct.main()
