# &&, ||, !, if, unless and cond over atoms that may be false, nil or
# true and values of other types: false and nil are falsy, every other
# atom truthy, and a && b gives false for false, as Elixir's.
defmodule Main do
  def main() do
    flags = [false, :yes, nil]
    y = hd(flags)
    for x <- [false, nil, true, :ok] do
      IO.inspect({x, x && 5, x && 2.5, x && "s", x && true, x && x == :ok, x && :y, x && nil})
      IO.inspect({x || 5, x || 2.5, x || "d", x || true, x || false, x || :z, x || nil})
      IO.inspect({!x, !!x, x && !y, y && !x, !x && 5, !x || 5})
      IO.inspect({if(x, do: 1, else: 2), unless(x, do: 1, else: 2), if(x && true, do: 1, else: 2), if(x || false, do: 1, else: 2)})
      IO.inspect(cond do
        x -> "first"
        true -> "second"
      end)
    end
    m = %{"a" => false, "b" => nil, "c" => :on}
    for k <- ["a", "b", "c", "d"] do
      IO.inspect({k, m[k] && 5, m[k] || 5, m[k] && true, m[k] || true, m[k] && :y, m[k] || :z, !m[k]})
    end
    opts = [a: false, c: :on]
    for k <- [:a, :b, :c] do
      IO.inspect({k, Keyword.get(opts, k) && "s", Keyword.get(opts, k) || "t"})
    end
    IO.inspect(Enum.map(flags, fn f -> f && 1 end))
    IO.inspect(Enum.map(flags, &(&1 || 0)))
    for x <- [true, false] do
      IO.inspect({x and 5, x or 5, not x, x && 5, x || 5})
      IO.inspect({x && y, if(x && y, do: 1, else: 2), !(x && y), x || y, if(x || y, do: 1, else: 2)})
    end
  end
end
Main.main()
