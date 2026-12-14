# A function written without its types where a function of known type is
# taken: the default Map.get and Enum.at give, beside the map's or the
# list's functions.
defmodule Main do
  def main() do
    f = Map.get(%{"a" => &Integer.to_string/1}, "b", fn n -> "n" <> Integer.to_string(n * 2) end)
    IO.inspect(f.(21))
    g = Map.get(%{"a" => &String.length/1}, "a", fn _s -> 0 end)
    IO.inspect(g.("four"))
    h = Enum.at([&String.upcase/1], 1, fn s -> s <> "!" end)
    IO.inspect(h.("hi"))
    k = Enum.at([&String.upcase/1], 0, fn s -> s <> "!" end)
    IO.inspect(k.("hi"))
  end
end

Main.main()
