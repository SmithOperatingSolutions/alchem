defmodule StringForms do
  def greet("Dr. " <> name) do
    "Hello, Doctor #{name}"
  end
  def greet(name) do
    "Hello, #{name}"
  end

  def kind(x) when x < 0 do
    "negative"
  end
  def kind(_) do
    "non-negative"
  end

  def main() do
    IO.puts(greet("Dr. Who"))
    IO.puts(greet("Ann"))
    IO.puts(kind(-1) <> " " <> kind(2))
    IO.inspect(String.slice("hello world", 0..4))
    IO.inspect(String.slice("hello world", 6..-1//1))
    IO.inspect(?a)
    IO.inspect([?\n, ?\s, ?é])
    IO.inspect(String.to_charlist("hi"))
    IO.inspect(Enum.map_join([1, 2, 3], "-", &(&1 * 2)))
    IO.inspect(String.split("a b  c"))
    IO.inspect(String.replace("a.b.c", ".", "/", global: false))
    IO.inspect(Integer.digits(1234))
    IO.inspect(Enum.take_while([1, 2, 5, 1], &(&1 < 3)))
    IO.inspect(Enum.dedup([1, 1, 2, 2, 1]))
    IO.inspect(Enum.scan([1, 2, 3], &(&1 + &2)))
    IO.inspect(String.capitalize("hello WORLD"))
    IO.inspect(Enum.sum(for x <- 1..10, rem(x, 3) == 0, do: x))
  end
end


StringForms.main()
