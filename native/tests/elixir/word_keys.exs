defmodule WordKeys do
  # Keys that are words of the language, do:, end:, fn:, else: and the
  # like: in a map written with atom keys, of one value type or several,
  # read with [ ] and with a dot, m.else, as Elixir reads them.
  def main() do
    IO.inspect(%{do: 1})
    m = %{a: 1, end: 2}
    IO.inspect(m[:end])
    IO.inspect(m.end)
    IO.inspect(Map.get(m, :a))
    f = %{fn: 3, when: 4}
    IO.inspect(f.fn + f.when)
    r = %{a: 1, else: "x"}
    IO.inspect(r.else)
    IO.inspect(r[:else])
    w = %{do: 1, a: 2}
    IO.inspect(w.do)
    IO.inspect(%{nil: 5, true: 6}.true)
    IO.inspect(map_size(%{do: 1, end: 2, fn: 3}))
  end
end

WordKeys.main()
