# A capture of a library function written where no function type is
# expected, in a map, a list or a tuple, or given to a function of the
# program that takes any value, takes the types the library function
# takes, as Elixir calls it.
defmodule Main do
  def either(a, _b), do: a

  def apply_all(fs, x), do: Enum.map(fs, fn f -> f.(x) end)

  def main() do
    m = %{len: &String.length/1, up: &String.upcase/1}
    IO.inspect(m.len.("abc"))
    IO.inspect(m.up.("abc"))
    IO.inspect(Map.get(m, :len).("héllo"))
    fs = [&String.length/1, &byte_size/1]
    IO.inspect(Enum.map(fs, fn f -> f.("héllo") end))
    IO.inspect(apply_all([&String.reverse/1, &String.trim/1], " ab "))
    t = {&Integer.to_string/1, &String.to_integer/1}
    IO.inspect(elem(t, 0).(42))
    IO.inspect(elem(t, 1).("17") + 1)
    f = either(&String.length/1, &String.length/1)
    IO.inspect(f.("four"))
    g = either(&String.upcase/1, &String.downcase/1)
    IO.inspect(g.("MiXed"))
    ops = %{"pad" => &String.pad_leading/2}
    IO.inspect(ops["pad"].("7", 3))
  end
end
Main.main()
