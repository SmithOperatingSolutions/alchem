# A function whose clauses give atoms, among them nil, true and false, as
# Elixir's booleans are atoms: an atom, which stands as a condition and is
# compared as any other.
defmodule Main do
  def level(n) do
    case rem(n, 3) do
      0 -> false
      1 -> nil
      _ -> :high
    end
  end

  def checked(n) do
    case n do
      0 -> true
      _ -> :pending
    end
  end

  def sign(n) do
    if n > 0, do: :positive, else: n == 0
  end

  def f(0), do: false
  def f(1), do: nil
  def f(_), do: :yes

  def main() do
    IO.inspect(Enum.map([0, 1, 2], &level/1))
    IO.inspect(Enum.map([0, 1], &checked/1))
    IO.inspect(Enum.map([-1, 0, 1], &sign/1))
    IO.inspect(Enum.map([0, 1, 2], &f/1))
    for n <- [0, 1, 2] do
      l = level(n)
      IO.inspect({l, if(l, do: "set", else: "unset"), l == :high, l == false, is_nil(l), !l})
    end
    IO.inspect(checked(0) == true)
    IO.inspect(Enum.count([-1, 0, 1], fn n -> sign(n) == :positive end))
  end
end
Main.main()
