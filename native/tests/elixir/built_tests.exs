defmodule BuiltTests do
  # A clause that tests how a value is built (is_function, is_pid, is_port)
  # in a function whose calls give it values that are not built so: the
  # test is false of each of them, as Elixir's, and the other clauses take
  # them.
  def kind(x) when is_function(x), do: :function
  def kind(x) when is_integer(x), do: :integer
  def kind(x) when is_binary(x), do: :string
  def kind(_), do: :other

  def arity(x) when is_function(x, 1), do: :one
  def arity(x) when is_function(x, 2), do: :two
  def arity(x) when is_float(x), do: :float
  def arity(_), do: :none

  def process(x) when is_pid(x), do: :pid
  def process(x) when is_port(x), do: :port
  def process(x) when is_atom(x), do: :atom
  def process(_), do: :value

  # Lists, maps and tuples among what the calls give.
  def shape(x) when is_function(x), do: :function
  def shape(x) when is_pid(x), do: :pid
  def shape(x) when is_list(x), do: :list
  def shape(x) when is_map(x), do: :map
  def shape(x) when is_tuple(x), do: :tuple
  def shape(_), do: :plain

  def text(x) when is_function(x, 0), do: "a function"
  def text(x) when is_binary(x), do: x
  def text(x), do: inspect(x)

  def main do
    IO.inspect({kind(3), kind("a"), kind(:b), kind(2.5), kind(true)})
    IO.inspect({arity(1.5), arity(2), arity("x")})
    IO.inspect({process(:ok), process(1), process("p")})
    IO.inspect({shape([1, 2]), shape(%{a: 1}), shape({1, "b"}), shape(7), shape("s")})
    IO.inspect(Enum.map([1, 2], &kind/1))
    IO.puts(text("plain") <> " " <> text(4) <> " " <> text(:atom))
  end
end

BuiltTests.main()
