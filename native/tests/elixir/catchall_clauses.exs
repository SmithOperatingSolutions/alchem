defmodule CatchallClauses do
  def told(:a), do: "a"
  def told(_), do: "other"

  def zero(0), do: "zero"
  def zero(_), do: "not zero"

  def exact("x"), do: "the x"
  def exact(_other), do: "not the x"

  def two(:a), do: "a"
  def two(:b), do: "b"
  def two(_), do: "neither"

  def paired(:skip, _), do: "skipped"
  def paired(_, n), do: Integer.to_string(n)

  def same(:a), do: "a"
  def same(_), do: "another atom"

  def main do
    # Called with each type.
    IO.inspect({told(:a), told(4), told("s")})
    IO.inspect({zero(0), zero("s"), zero(:z)})
    IO.inspect({exact("x"), exact(1), exact("y")})
    IO.inspect({two(:a), two(:b), two(1.5), two([1])})
    IO.inspect({paired(:skip, 1), paired(2, 3), paired("s", 4)})
    # Over a list of several types, written out and as a reference.
    IO.inspect(Enum.map([:a, 4, "s"], fn v -> told(v) end))
    IO.inspect(Enum.map([:a, 4, "s"], &told/1))
    IO.inspect(Enum.map([0, "s", 1], &zero/1))
    IO.inspect(Enum.map([:a, 1, [2], {3, 4}], fn v -> two(v) end))
    # Called with one type alone, the function is of that type.
    IO.inspect({same(:a), same(:b)})
    IO.inspect(Enum.map([:a, :c], &same/1))
  end
end

CatchallClauses.main()
