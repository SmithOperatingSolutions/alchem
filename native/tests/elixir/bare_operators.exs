defmodule BareOperators do
  import Bitwise

  # A call written without brackets whose first argument starts with a
  # sign, a complement, a ! or a bracket, as Elixir reads each: the
  # argument runs to the line's end.
  def twice(x), do: x * 2

  def pair(a, b), do: {a, b}

  def main do
    a = 5
    IO.puts -a
    IO.inspect -a + 3 == -2
    IO.inspect (-a + 3) == -2
    IO.inspect (a + 1) * 2
    IO.inspect (a + 1) * 2 == 12
    IO.inspect (a + 1)
    IO.inspect (a)
    IO.inspect ~~~a
    IO.inspect ~~~a ^^^ 1
    IO.inspect (~~~a ^^^ 1) == -5
    IO.inspect !is_nil(a)
    IO.inspect !is_nil(a) and a > 1
    IO.inspect twice -a
    IO.inspect twice (a + 1) * 2
    IO.inspect pair -a, 1
    IO.inspect pair (a + 1) * 2, -a
    y = twice -a
    IO.inspect y
    z = twice (a - 1) + 1
    IO.inspect z
    IO.inspect a - 1
    IO.inspect(a - 1)
    IO.inspect(twice(a) - 1)
    IO.puts Integer.to_string -a
    IO.puts Integer.to_string (a + 1) * 2
    send self(), -a

    receive do
      x -> IO.inspect x
    end

    IO.puts (a + 1)
    IO.puts(-a)
  end
end

BareOperators.main()
