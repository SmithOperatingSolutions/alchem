# Atoms named as Elixir's words and operators are atoms wherever they
# stand: in a one-line if, a keyword list, a list, a case arm, a block.
defmodule Main do
  def kind(n) do
    if n > 0, do: :has, else: :not
  end

  def word(x) do
    case x do
      :not -> "not"
      :and -> "and"
      _ -> "other"
    end
  end

  def main() do
    x = if 1 > 0, do: :has, else: :not
    IO.inspect(x)
    y = if 1 < 0, do: :yes, else: :not
    IO.inspect(y)
    IO.inspect(kind(0))
    IO.inspect([a: :not, b: :and, c: :or, d: :in, e: :when])
    IO.inspect([:not, :and, :or, :in, :when])
    z = if 1 > 0 do :yes else :not end
    IO.inspect(z)
    IO.inspect({:not, 1})
    IO.inspect(word(:not))
    IO.inspect(word(:and))
    IO.inspect(Atom.to_string(:not))
  end
end

Main.main()
