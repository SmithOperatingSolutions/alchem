defmodule DottedCalls do
  def f(), do: :module_f
  def f(x), do: x + 100
  def twice(g, x), do: g.(g.(x))
  def given(f), do: f.()

  def main() do
    IO.inspect({f(), f(1)})
    f = fn -> :var_f end
    IO.inspect(f.())
    IO.inspect(f())
    f = fn -> :var_f_again end
    IO.inspect(f.())
    f = fn x -> x * 3 end
    IO.inspect(f.(2))
    IO.inspect(f(2))
    IO.inspect(2 |> f.())
    IO.inspect(f.(f.(1)))
    IO.inspect(twice(f, 1))
    IO.inspect(twice(&f/1, 1))
    IO.inspect(given(fn -> :given end))
    k = fn -> 5 end
    m = fn k -> k.() end
    IO.inspect(m.(fn -> 6 end))
    IO.inspect(k.())
    h = fn -> 3 end
    case fn -> 4 end do
      h -> IO.inspect(h.())
    end
    IO.inspect(h.())
    fs = [fn -> 1 end, fn -> 2 end]
    IO.inspect(Enum.map(fs, fn h -> h.() end))
    IO.inspect(for h <- fs, do: h.())
    {h, _} = {fn -> 7 end, 0}
    IO.inspect(h.())
    length = fn xs -> {:mine, xs} end
    IO.inspect(length.([1, 2]))
    IO.inspect(length([1, 2]))
    n = 10
    add = fn x -> x + n end
    n = 20
    IO.inspect({add.(1), n})
    add = fn x -> add.(x) * 2 end
    IO.inspect(add.(1))
  end
end
DottedCalls.main()
