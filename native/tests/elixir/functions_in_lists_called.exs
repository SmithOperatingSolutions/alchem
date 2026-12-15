# A list of functions without types, &abs/1 or fn x -> ... end, bound to
# a name and called later with a float: each takes the types of the first
# call of one of them, hd(fs).(x), Enum.at, List.first or List.last of
# the list, within Enum.map over it or in a for over it, as one bound to
# a name alone does.
defmodule Main do
  def main() do
    fs = [&abs/1]
    IO.inspect(hd(fs).(-2.5))
    gs = [&abs/1, fn x -> x * 2 end]
    IO.inspect(Enum.map(gs, fn g -> g.(-1.5) end))
    hs = [fn x -> x + 1 end, fn x -> x - 1 end]
    for h <- hs, do: IO.inspect(h.(0.5))
    ks = [fn x -> x / 4 end, &abs/1]
    IO.inspect({Enum.at(ks, 1).(-0.25), List.first(ks).(1.0), List.last(ks).(-3.5)})
    js = [fn a, b -> a * b end, fn a, b -> a + b end]
    Enum.each(js, fn j -> IO.inspect(j.(1.5, 2)) end)
    ns = [&abs/1, fn x -> x * 3 end]
    IO.inspect(Enum.map(ns, fn n -> n.(-2) end))
  end
end

Main.main()
