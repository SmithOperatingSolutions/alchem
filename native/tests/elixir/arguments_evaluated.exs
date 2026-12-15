defmodule Pt do
  defstruct x: 0, y: 0
end

defmodule ArgumentsEvaluated do
  # Elixir evaluates every argument of a call, left to right and once,
  # before the call: so here, where a map's function is given a record (a
  # map written with atom keys) or a struct, whatever the function does
  # with them.
  def said(tag, value) do
    IO.puts("evaluated " <> tag)
    value
  end

  def sent(tag, value) do
    send(self(), {:evaluated, tag})
    value
  end

  def received() do
    receive do
      {:evaluated, tag} -> [tag | received()]
    after
      0 -> []
    end
  end

  # (The value, after raising where the tag says to.)
  def raised(tag, value) do
    if tag != "" do
      raise ArgumentError, "raised by #{tag}"
    else
      value
    end
  end

  def rescued(f) do
    try do
      f.()
    rescue
      e in ArgumentError -> IO.puts(Exception.message(e))
    end
  end

  # (A record's fields, which inspect would write in an order of the VM's.)
  def shown(r), do: {r.a, r.b, r.s}

  # (A record's map function as what a function gives.)
  def b_of(r), do: Map.get(r, :b)

  def has_b(r) do
    Map.has_key?(said("record", r), :b)
  end

  def main() do
    m = %{a: true, b: 1, s: "x"}
    p = %Pt{x: 1}
    IO.puts("-- record, printed")
    IO.inspect(Map.get(said("map", m), :b, said("default", 0)))
    IO.inspect(Map.get(said("map", m), :a, said("default", :unset)))
    IO.inspect(Map.get(said("map", m), :zz, said("default", 0)))
    IO.inspect(Map.get(said("map", m), :zz))
    IO.inspect(Map.has_key?(said("map", m), :b))
    IO.inspect(Map.has_key?(said("map", m), :zz))
    IO.inspect(Enum.sort(Map.keys(said("map", m))))
    IO.inspect(shown(Map.update(said("map", m), :b, said("default", 0), said("fun", fn x -> x + 1 end))))
    IO.inspect(shown(Map.put(said("map", m), :b, said("value", 2))))
    IO.inspect(Map.fetch(said("map", m), :b))
    IO.inspect(Map.fetch!(said("map", m), :b))
    IO.inspect(map_size(said("map", m)))
    IO.puts("-- record, piped")
    IO.inspect(said("map", m) |> Map.get(:b, said("default", 0)))
    IO.inspect(said("map", m) |> Map.has_key?(:b))
    IO.inspect(said("map", m) |> Map.keys() |> Enum.sort())
    IO.inspect(shown(said("map", m) |> Map.update(:b, said("default", 0), fn x -> x * 10 end)))
    IO.inspect(shown(said("map", m) |> Map.put(:s, said("value", "y"))))
    IO.inspect(said("map", m) |> Map.fetch(:s))
    IO.inspect(said("map", m) |> map_size())
    IO.puts("-- struct, printed")
    IO.inspect(Map.get(said("struct", p), :x, said("default", 0)))
    IO.inspect(Map.get(said("struct", p), :zz, said("default", 0)))
    IO.inspect(Map.get(said("struct", p), :zz))
    IO.inspect(Map.get(said("struct", p), :__struct__))
    IO.inspect(Map.has_key?(said("struct", p), :x))
    IO.inspect(Map.has_key?(said("struct", p), :zz))
    IO.inspect(Enum.sort(Map.keys(said("struct", p))))
    IO.inspect(said("struct", p) |> Map.keys() |> Enum.sort())
    IO.inspect(said("struct", p) |> Map.get(:zz, said("default", 0)))
    IO.puts("-- the value of a function")
    IO.inspect(b_of(m))
    IO.inspect(has_b(m))
    f = fn -> Map.get(said("map", m), :b, said("default", 0)) end
    IO.inspect(f.())
    g = fn r -> Map.update(said("map", r), :b, said("default", 0), fn x -> x - 1 end) end
    IO.inspect(shown(g.(m)))
    IO.puts("-- sent")
    _got = Map.get(sent("map", m), :b, sent("default", 0))
    _missing = Map.get(sent("map", m), :zz, sent("default", 0))
    _has = Map.has_key?(sent("map", m), :b)
    _keys = Map.keys(sent("map", m))
    _updated = Map.update(sent("map", m), :b, sent("default", 0), sent("fun", fn x -> x + 1 end))
    _put = Map.put(sent("map", m), :b, sent("value", 2))
    _struct_missing = Map.get(sent("struct", p), :zz)
    _struct_keys = Map.keys(sent("struct", p))
    IO.inspect(received())
    IO.puts("-- raised")
    rescued(fn -> IO.inspect(Map.get(m, :b, raised("the default", 0))) end)
    rescued(fn -> IO.inspect(Map.get(raised("the record", m), :b, 0)) end)
    rescued(fn -> IO.inspect(Map.has_key?(raised("the record", m), :b)) end)
    rescued(fn -> IO.inspect(Enum.sort(Map.keys(raised("the record", m)))) end)
    rescued(fn -> IO.inspect(shown(Map.update(m, :b, raised("the default", 0), fn x -> x + 1 end))) end)
    rescued(fn -> IO.inspect(raised("the record", m) |> Map.has_key?(:b)) end)
    rescued(fn -> IO.inspect(Map.get(m, :zz, raised("the default", 0))) end)
    rescued(fn -> IO.inspect(Map.get(p, :x, raised("the default", 0))) end)
    rescued(fn -> IO.inspect(Map.get(raised("the struct", p), :zz, 0)) end)
    rescued(fn -> IO.inspect(Enum.sort(Map.keys(raised("the struct", p)))) end)
  end
end

ArgumentsEvaluated.main()
