defmodule UntypedFunctions do
  def fact(0), do: 1
  def fact(n) when n > 0, do: n * fact(n - 1)

  def sum([]), do: 0
  def sum([h | t]), do: h + sum(t)

  def greet(name, greeting \\ "Hello") do
    greeting <> ", " <> name <> "!"
  end

  def classify(n) when n < 0, do: :negative
  def classify(0), do: :zero
  def classify(_), do: :positive

  def stats(list) do
    {Enum.min(list), Enum.max(list), length(list)}
  end

  def shout(text) do
    text
    |> String.upcase()
    |> String.replace(" ", "_")
  end

  defp double(x), do: x * 2

  def doubled(list), do: Enum.map(list, &double/1)

  def even?(0), do: true
  def even?(n), do: odd?(n - 1)
  def odd?(0), do: false
  def odd?(n), do: even?(n - 1)

  def main do
    IO.inspect(fact(10))
    IO.inspect(sum([1, 2, 3, 4]))
    IO.puts(greet("Ann"))
    IO.puts(greet("Bo", "Hi"))
    IO.inspect(Enum.map([-2, 0, 5], &classify/1))
    IO.inspect(stats([3, 1, 4, 1, 5]))
    IO.puts(shout("hello big world"))
    IO.inspect(doubled([1, 2, 3]))
    IO.inspect({even?(10), odd?(7)})
  end
end

UntypedFunctions.main()
