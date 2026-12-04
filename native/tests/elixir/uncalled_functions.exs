defmodule Tools do
  def unused(x), do: x * 2

  def shape(:circle, r), do: 3 * r * r
  def shape(:square, s), do: s * s
  def shape(_, _) do
    0
  end

  def outer(text) do
    inner(text) <> "!"
  end

  defp inner(text), do: String.upcase(text)

  def also_unused(n), do: double(n) + 1

  def double(n), do: n * 2
end

defmodule Main do
  def never(a, b) do
    {a, b}
  end

  def main do
    IO.inspect(Tools.double(4))
    IO.puts("done")
  end
end

Main.main()
