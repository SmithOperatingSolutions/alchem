# Functions written without types where only what is around them says
# their types: an fn in a list a call of the list's value calls, a
# library function of several forms in a list, an fn bound to a name and
# called within an fn given to Enum's function of a list or to a function
# of the program, and fns in maps within maps.
defmodule Main do
  def show(g), do: IO.inspect(g.())

  def main() do
    IO.inspect((hd([fn x -> x + 1 end])).(2))
    IO.inspect(hd([&abs/1]).(-3))
    IO.inspect(Enum.map([&abs/1], fn g -> g.(-2) end))
    fs = [&abs/1, &(&1 * 2)]
    IO.inspect(Enum.map(fs, fn g -> g.(-2) end))
    IO.inspect(Enum.map([-1.5], &abs/1))
    f = fn x -> x * 2 end
    Enum.each([1, 2], fn i -> IO.inspect(f.(i)) end)
    show(fn -> Enum.map([1, 2], fn i -> f.(i) end) end)
    show(fn -> [f.(3)] end)
    m = %{g: %{f: fn x -> x + 1 end, h: fn s -> s <> "!" end}, k: 1}
    IO.inspect(m.g.f.(2))
    IO.inspect(m.g.h.("a"))
    t = {1, [fn x -> x * 2 end]}
    IO.inspect(hd(elem(t, 1)).(4))
  end
end

Main.main()
