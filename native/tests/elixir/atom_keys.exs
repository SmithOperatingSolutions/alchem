defmodule AtomKeys do
  def main do
    # Keys written as keywords, and those that need quotes.
    m = %{"a b": 1, c: 2}
    %{"a b": x} = m
    IO.inspect(x)
    IO.inspect(%{m | "a b": 5}[:"a b"])
    case m do
      %{"a b": 1, c: c} -> IO.inspect(c)
    end
    # Elixir orders atom keys by the atom table, which can differ between
    # runs: one key per map, or the entries sorted.
    IO.inspect(%{a: 1})
    IO.inspect(Enum.sort(Map.to_list(%{a: 1, b: 2})))
    IO.inspect(%{:"a-b" => 1})
    IO.inspect(%{a?: 3})
    IO.inspect(%{b!: 4})
    IO.inspect(%{"A": 1})
    IO.inspect(%{Ab: 1})
    IO.inspect(%{ok?: true})
    IO.inspect(Map.pop!(%{a: 1, b: 2}, :a))
    IO.inspect(%{1 => %{n: %{"in side": [1, 2]}}})
    IO.inspect(Map.get(%{"a b": [1, 2]}, :"a b"))
    # Keyword lists and the keywords that end a call or a tuple.
    IO.inspect(["my key": 1, ok: 2])
    IO.inspect(Keyword.merge([a: 1], "b c": 2))
    IO.inspect(Keyword.get([verbose: true, "max size": 9], :"max size"))
    IO.inspect({:t, "x y": 1})
    # Dates of years before 1.
    IO.inspect(~D[-0005-03-01])
    IO.inspect(~D[-0004-02-29] == Date.new!(-4, 2, 29))
    IO.inspect(~N[-0005-03-01 10:00:00.250])
    IO.inspect(~U[-0005-03-01 10:00:00Z])
    IO.inspect(Date.from_iso8601("-0005-03-01"))
    IO.inspect(Date.from_iso8601("--0005-03-01"))
    IO.inspect(Date.add(~D[-0001-12-31], 1))
    IO.inspect(Date.diff(~D[0001-01-01], ~D[-0001-01-01]))
    IO.inspect(NaiveDateTime.from_iso8601("-0001-02-03T04:05:06"))
  end
end

AtomKeys.main()
