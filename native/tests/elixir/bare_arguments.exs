# Calls without brackets whose first argument is no name: a bracket after a
# space, which starts it, an fn, a capture, a constant, nil, not x, a list.
defmodule BareArguments do
  @c 7
  def f(x), do: x
  def two(x, y), do: {x, y}
  def app(g), do: g.(2)
  def inc(x), do: x + 1

  def main() do
    m = %{x: 5, l: [1, 2]}
    IO.inspect f (m).x
    IO.inspect two (1), 2
    IO.inspect two (1 + 1) * 3, 2
    r = app &inc/1
    IO.inspect r
    s = app & &1 * 3
    IO.inspect s
    t = app fn x -> x * 5 end
    IO.inspect t
    u = f @c
    IO.inspect u
    v = f nil
    IO.inspect v
    w = f not false
    IO.inspect w
    IO.inspect f true
    IO.inspect f !(1 == 2)
    IO.inspect Enum.map [1, 2], &inc/1
    IO.inspect Enum.sum [1, 2]
    IO.inspect f 'ab'
    y = f (m.l)
    IO.inspect y
    IO.inspect(!:a)
    z = cond do
      m.l == [] -> 1
      true -> 2
    end
    IO.inspect z
    spawn fn -> :ok end
    Enum.each [1, 2], & IO.puts(&1 * 10)
    IO.inspect Enum.filter [1, 2], & &1 > 1
    IO.inspect if z == 2, do: "two", else: "none"
    q = case z do
      2 ->
        cond do
          m[:x] == 5 -> "yes"
          true -> "no"
        end
      _ -> "none"
    end
    IO.puts q
  end
end

BareArguments.main()
