defmodule LiteralClauses do
  def told(:a), do: "the a"
  def told(:b), do: "the b"
  def told(n) when is_integer(n), do: "a number"

  def zero(0), do: "zero"
  def zero(n) when is_binary(n), do: "text " <> n

  def exact("x"), do: "the x"
  def exact(n) when is_integer(n), do: "number " <> Integer.to_string(n + 1)

  def three(:a), do: "a"
  def three(n) when is_integer(n), do: "int"
  def three(n) when is_binary(n), do: "text"

  def late(n) when is_integer(n), do: "int"
  def late(:a), do: "a"

  def sized(:none), do: 0
  def sized(l) when is_list(l), do: length(l)

  def paired(:skip, _), do: "skipped"
  def paired(n, m) when is_integer(n), do: Integer.to_string(n + m)

  def main do
    # Called with each type.
    IO.inspect({told(:a), told(:b), told(4)})
    IO.inspect({zero(0), zero("x")})
    IO.inspect({exact("x"), exact(4)})
    IO.inspect({three(:a), three(4), three("s")})
    IO.inspect({late(:a), late(4)})
    IO.inspect({sized(:none), sized([1, 2])})
    IO.inspect({paired(:skip, 1), paired(2, 3)})
    # Over a list of several types, written out and as a reference.
    IO.inspect(Enum.map([:a, :b, 4], fn v -> told(v) end))
    IO.inspect(Enum.map([:a, 4], &told/1))
    IO.inspect(Enum.map([:a, 4, "s"], fn v -> three(v) end))
    IO.inspect(Enum.map([0, "y"], fn v -> zero(v) end))
    # Called with one type alone, the function is of that type.
    IO.inspect(Enum.map([1, 2], fn v -> late(v) end))
    # A value no clause takes.
    IO.puts(try do
      Enum.join(Enum.map([:a, :c], fn v -> told(v) end), ", ")
    rescue
      _ in FunctionClauseError -> "no clause"
    end)
  end
end

LiteralClauses.main()
