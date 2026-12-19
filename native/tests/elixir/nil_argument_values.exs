defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def int_collection_at_1() do
    show(fn ->
      l = [1, 2]
      inspect([Enum.at(l, 5)])
    end)
    show(fn ->
      l = [1, 2]
      inspect([Enum.at(l, 5), 1])
    end)
    show(fn ->
      l = [1, 2]
      inspect([1, Enum.at(l, 5)])
    end)
    show(fn ->
      l = [1, 2]
      inspect({Enum.at(l, 5), 1})
    end)
    show(fn ->
      l = [1, 2]
      inspect(%{"a" => Enum.at(l, 5)})
    end)
    show(fn ->
      l = [1, 2]
      inspect([Enum.at(l, 5) | [1]])
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.sum([Enum.at(l, 5), 1]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.max([Enum.at(l, 5), 1]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.min([Enum.at(l, 5), 1]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.sort([Enum.at(l, 5), 1]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.join([Enum.at(l, 5), 1], ","))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) in [1, 2])
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.take([1, 2], Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.drop([1, 2], Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at([1, 2], Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(1..Enum.at(l, 5))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.to_list(1..Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.to_list(Enum.at(l, 5)..3))
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.duplicate(0, Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.map([1, 2], fn x -> x + Enum.at(l, 5) end))
    end)
    :ok
  end

  def int_collection_at_2() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.reduce([1, 2], Enum.at(l, 5), fn x, a -> x + a end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.count([Enum.at(l, 5), 1]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.filter([Enum.at(l, 5), 1], fn x -> x != nil end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.reject([Enum.at(l, 5), 1], &is_nil/1))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.chunk_every([1, 2], Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.insert_at([1], Enum.at(l, 5), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.sort([Enum.at(l, 5), 1, nil, 3]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.uniq([Enum.at(l, 5), 1, Enum.at(l, 5)]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.sum([Enum.at(l, 5)]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.sum(Enum.map([1], fn _ -> Enum.at(l, 5) end)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.get(%{"a" => 1}, "b", Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.slice([1, 2, 3], Enum.at(l, 5), 1))
    end)
    show(fn ->
      l = [1, 2]
      inspect(:timer.sleep(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(for x <- [Enum.at(l, 5), 1], do: x)
    end)
    show(fn ->
      l = [1, 2]
      inspect(for x <- [1], do: x + Enum.at(l, 5))
    end)
    :ok
  end

  def int_match_at() do
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 5) do nil -> :none
        x -> x end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 5) do 1 -> :one
        _ -> :other end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 5) do x when x > 1 -> :big
        _ -> :small end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 5) do x when is_integer(x) -> :int
        _ -> :other end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 5) do x when is_nil(x) -> :none
        _ -> :some end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 5) do x when x == nil -> :none
        _ -> :some end)
    end)
    show(fn ->
      l = [1, 2]
      x = Enum.at(l, 5)
      inspect(x)
    end)
    show(fn ->
      l = [1, 2]
      1 = Enum.at(l, 5)
      inspect(:matched)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 5) do 1 -> :one end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case {Enum.at(l, 5), 1} do {nil, _} -> :none
        {a, b} -> a + b end)
    end)
    show(fn ->
      l = [1, 2]
      y = Enum.at(l, 5)
      inspect(y + 1)
    end)
    show(fn ->
      l = [1, 2]
      {a, b} = {Enum.at(l, 5), 2}
      inspect(a + b)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 5) do x when x + 1 > 2 -> :big
        _ -> :small end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 5) do x when rem(x, 2) == 0 -> :even
        _ -> :other end)
    end)
    show(fn ->
      l = [1, 2]
      [a] = [Enum.at(l, 5)]
      inspect(a + 1)
    end)
    :ok
  end

  def int_call_at() do
    show(fn ->
      l = [1, 2]
      f = fn x -> x + 1 end
      inspect(f.(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      f = fn x -> x end
      inspect(f.(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) |> Kernel.+(1))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) |> to_string())
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) |> Integer.to_string())
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) |> inspect())
    end)
    show(fn ->
      l = [1, 2]
      inspect(then(Enum.at(l, 5), fn x -> x + 1 end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) |> then(fn x -> x end))
    end)
    show(fn ->
      l = [1, 2]
      f = &(&1 + 1)
      inspect(f.(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.map([1], fn _ -> Enum.at(l, 5) end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.map([1], fn _ -> Enum.at(l, 5) + 1 end))
    end)
    :ok
  end

  def int_collection_idx() do
    show(fn ->
      m = %{"a" => 1}
      inspect([m["b"]])
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Enum.min([m["b"], 1]))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Enum.drop([1, 2], m["b"]))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(for x <- [1], do: x + m["b"])
    end)
    :ok
  end

  def int_match_idx() do
    show(fn ->
      m = %{"a" => 1}
      inspect(case m["b"] do nil -> :none
        x -> x end)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(case m["b"] do x when x > 1 -> :big
        _ -> :small end)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(case m["b"] do x when is_nil(x) -> :none
        _ -> :some end)
    end)
    show(fn ->
      m = %{"a" => 1}
      1 = m["b"]
      inspect(:matched)
    end)
    show(fn ->
      m = %{"a" => 1}
      y = m["b"]
      inspect(y + 1)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(case m["b"] do x when x + 1 > 2 -> :big
        _ -> :small end)
    end)
    show(fn ->
      m = %{"a" => 1}
      [a] = [m["b"]]
      inspect(a + 1)
    end)
    :ok
  end

  def int_call_idx() do
    show(fn ->
      m = %{"a" => 1}
      f = fn x -> x + 1 end
      inspect(f.(m["b"]))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] |> Kernel.+(1))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] |> Integer.to_string())
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] |> then(fn x -> x end))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Enum.map([1], fn _ -> m["b"] end))
    end)
    :ok
  end

  def int_collection_get() do
    show(fn ->
      m = %{"a" => 1}
      inspect([Map.get(m, "b")])
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Enum.min([Map.get(m, "b"), 1]))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Enum.drop([1, 2], Map.get(m, "b")))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(for x <- [1], do: x + Map.get(m, "b"))
    end)
    :ok
  end

  def int_match_get() do
    show(fn ->
      m = %{"a" => 1}
      inspect(case Map.get(m, "b") do nil -> :none
        x -> x end)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(case Map.get(m, "b") do x when x > 1 -> :big
        _ -> :small end)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(case Map.get(m, "b") do x when is_nil(x) -> :none
        _ -> :some end)
    end)
    show(fn ->
      m = %{"a" => 1}
      1 = Map.get(m, "b")
      inspect(:matched)
    end)
    show(fn ->
      m = %{"a" => 1}
      y = Map.get(m, "b")
      inspect(y + 1)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(case Map.get(m, "b") do x when x + 1 > 2 -> :big
        _ -> :small end)
    end)
    show(fn ->
      m = %{"a" => 1}
      [a] = [Map.get(m, "b")]
      inspect(a + 1)
    end)
    :ok
  end

  def int_call_get() do
    show(fn ->
      m = %{"a" => 1}
      f = fn x -> x + 1 end
      inspect(f.(Map.get(m, "b")))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") |> Kernel.+(1))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") |> Integer.to_string())
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") |> then(fn x -> x end))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Enum.map([1], fn _ -> Map.get(m, "b") end))
    end)
    :ok
  end

  def int_collection_kw() do
    show(fn ->
      kw = [a: 1]
      inspect([kw[:b]])
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Enum.min([kw[:b], 1]))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Enum.drop([1, 2], kw[:b]))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(for x <- [1], do: x + kw[:b])
    end)
    :ok
  end

  def int_match_kw() do
    show(fn ->
      kw = [a: 1]
      inspect(case kw[:b] do nil -> :none
        x -> x end)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(case kw[:b] do x when x > 1 -> :big
        _ -> :small end)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(case kw[:b] do x when is_nil(x) -> :none
        _ -> :some end)
    end)
    show(fn ->
      kw = [a: 1]
      1 = kw[:b]
      inspect(:matched)
    end)
    show(fn ->
      kw = [a: 1]
      y = kw[:b]
      inspect(y + 1)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(case kw[:b] do x when x + 1 > 2 -> :big
        _ -> :small end)
    end)
    show(fn ->
      kw = [a: 1]
      [a] = [kw[:b]]
      inspect(a + 1)
    end)
    :ok
  end

  def int_call_kw() do
    show(fn ->
      kw = [a: 1]
      f = fn x -> x + 1 end
      inspect(f.(kw[:b]))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] |> Kernel.+(1))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] |> Integer.to_string())
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] |> then(fn x -> x end))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Enum.map([1], fn _ -> kw[:b] end))
    end)
    :ok
  end

  def int_collection_kwget() do
    show(fn ->
      kw = [a: 1]
      inspect([Keyword.get(kw, :b)])
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Enum.min([Keyword.get(kw, :b), 1]))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Enum.drop([1, 2], Keyword.get(kw, :b)))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(for x <- [1], do: x + Keyword.get(kw, :b))
    end)
    :ok
  end

  def int_match_kwget() do
    show(fn ->
      kw = [a: 1]
      inspect(case Keyword.get(kw, :b) do nil -> :none
        x -> x end)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(case Keyword.get(kw, :b) do x when x > 1 -> :big
        _ -> :small end)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(case Keyword.get(kw, :b) do x when is_nil(x) -> :none
        _ -> :some end)
    end)
    show(fn ->
      kw = [a: 1]
      1 = Keyword.get(kw, :b)
      inspect(:matched)
    end)
    show(fn ->
      kw = [a: 1]
      y = Keyword.get(kw, :b)
      inspect(y + 1)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(case Keyword.get(kw, :b) do x when x + 1 > 2 -> :big
        _ -> :small end)
    end)
    show(fn ->
      kw = [a: 1]
      [a] = [Keyword.get(kw, :b)]
      inspect(a + 1)
    end)
    :ok
  end

  def int_call_kwget() do
    show(fn ->
      kw = [a: 1]
      f = fn x -> x + 1 end
      inspect(f.(Keyword.get(kw, :b)))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) |> Kernel.+(1))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) |> Integer.to_string())
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) |> then(fn x -> x end))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Enum.map([1], fn _ -> Keyword.get(kw, :b) end))
    end)
    :ok
  end

  def int_collection_find() do
    show(fn ->
      l = [1, 2]
      inspect([Enum.find(l, fn x -> x > 5 end)])
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.min([Enum.find(l, fn x -> x > 5 end), 1]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.drop([1, 2], Enum.find(l, fn x -> x > 5 end)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(for x <- [1], do: x + Enum.find(l, fn x -> x > 5 end))
    end)
    :ok
  end

  def int_match_find() do
    show(fn ->
      l = [1, 2]
      inspect(case Enum.find(l, fn x -> x > 5 end) do nil -> :none
        x -> x end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.find(l, fn x -> x > 5 end) do x when x > 1 -> :big
        _ -> :small end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.find(l, fn x -> x > 5 end) do x when is_nil(x) -> :none
        _ -> :some end)
    end)
    show(fn ->
      l = [1, 2]
      1 = Enum.find(l, fn x -> x > 5 end)
      inspect(:matched)
    end)
    show(fn ->
      l = [1, 2]
      y = Enum.find(l, fn x -> x > 5 end)
      inspect(y + 1)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.find(l, fn x -> x > 5 end) do x when x + 1 > 2 -> :big
        _ -> :small end)
    end)
    show(fn ->
      l = [1, 2]
      [a] = [Enum.find(l, fn x -> x > 5 end)]
      inspect(a + 1)
    end)
    :ok
  end

  def int_call_find() do
    show(fn ->
      l = [1, 2]
      f = fn x -> x + 1 end
      inspect(f.(Enum.find(l, fn x -> x > 5 end)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) |> Kernel.+(1))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) |> Integer.to_string())
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) |> then(fn x -> x end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.map([1], fn _ -> Enum.find(l, fn x -> x > 5 end) end))
    end)
    :ok
  end

  def int_collection_first() do
    show(fn ->
      l = [1, 2]
      inspect([List.first(Enum.drop(l, 5))])
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.min([List.first(Enum.drop(l, 5)), 1]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.drop([1, 2], List.first(Enum.drop(l, 5))))
    end)
    show(fn ->
      l = [1, 2]
      inspect(for x <- [1], do: x + List.first(Enum.drop(l, 5)))
    end)
    :ok
  end

  def int_match_first() do
    show(fn ->
      l = [1, 2]
      inspect(case List.first(Enum.drop(l, 5)) do nil -> :none
        x -> x end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case List.first(Enum.drop(l, 5)) do x when x > 1 -> :big
        _ -> :small end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case List.first(Enum.drop(l, 5)) do x when is_nil(x) -> :none
        _ -> :some end)
    end)
    show(fn ->
      l = [1, 2]
      1 = List.first(Enum.drop(l, 5))
      inspect(:matched)
    end)
    show(fn ->
      l = [1, 2]
      y = List.first(Enum.drop(l, 5))
      inspect(y + 1)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case List.first(Enum.drop(l, 5)) do x when x + 1 > 2 -> :big
        _ -> :small end)
    end)
    show(fn ->
      l = [1, 2]
      [a] = [List.first(Enum.drop(l, 5))]
      inspect(a + 1)
    end)
    :ok
  end

  def int_call_first() do
    show(fn ->
      l = [1, 2]
      f = fn x -> x + 1 end
      inspect(f.(List.first(Enum.drop(l, 5))))
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) |> Kernel.+(1))
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) |> Integer.to_string())
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) |> then(fn x -> x end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.map([1], fn _ -> List.first(Enum.drop(l, 5)) end))
    end)
    :ok
  end

  def int_collection_var() do
    show(fn ->
      x = nil
      inspect([x])
    end)
    show(fn ->
      x = nil
      inspect(for x <- [1], do: x + x)
    end)
    :ok
  end

  def int_match_var() do
    show(fn ->
      x = nil
      inspect(case x do nil -> :none
        x -> x end)
    end)
    show(fn ->
      x = nil
      inspect(case x do x when is_nil(x) -> :none
        _ -> :some end)
    end)
    :ok
  end

  def int_call_var() do
    show(fn ->
      x = nil
      inspect(x |> then(fn x -> x end))
    end)
    show(fn ->
      x = nil
      inspect(Enum.map([1], fn _ -> x end))
    end)
    :ok
  end

  def int_collection_lit() do
    show(fn ->
      inspect([nil])
    end)
    show(fn ->
      inspect(Enum.min([nil, 1]))
    end)
    :ok
  end

  def int_match_lit() do
    show(fn ->
      inspect(case nil do nil -> :none
        x -> x end)
    end)
    show(fn ->
      inspect(case nil do x when is_nil(x) -> :none
        _ -> :some end)
    end)
    :ok
  end

  def int_call_lit() do
    show(fn ->
      inspect(nil |> then(fn x -> x end))
    end)
    show(fn ->
      inspect(Enum.map([1], fn _ -> nil end))
    end)
    :ok
  end

  def atom_atom_at_1() do
    show(fn ->
      l = [:a]
      inspect(Atom.to_string(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(to_string(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(inspect(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect("#{Enum.at(l, 3)}")
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 3) == :a)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 3) != :a)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 3) == nil)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 3) === nil)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 3) > :a)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 3) < :a)
    end)
    show(fn ->
      l = [:a]
      inspect(is_atom(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(is_nil(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(is_boolean(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(if Enum.at(l, 3) do 1 else 2 end)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 3) || :d)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 3) && :d)
    end)
    show(fn ->
      l = [:a]
      inspect(!Enum.at(l, 3))
    end)
    show(fn ->
      l = [:a]
      inspect(case Enum.at(l, 3) do :a -> 1
        nil -> 0
        _ -> 2 end)
    end)
    show(fn ->
      l = [:a]
      inspect(case Enum.at(l, 3) do :a -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = [:a]
      inspect(case Enum.at(l, 3) do x when is_atom(x) -> x
        _ -> :no end)
    end)
    :ok
  end

  def atom_atom_at_2() do
    show(fn ->
      l = [:a]
      inspect(Map.get(%{a: 1}, Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect([Enum.at(l, 3)])
    end)
    show(fn ->
      l = [:a]
      inspect([Enum.at(l, 3), :b])
    end)
    show(fn ->
      l = [:a]
      inspect({Enum.at(l, 3), :b})
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 3) in [:a, :b])
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.join([Enum.at(l, 3), :b], ","))
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.member?([:a], Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(Atom.to_string(Enum.at(l, 3)) <> "x")
    end)
    show(fn ->
      l = [:a]
      inspect(String.to_atom(Atom.to_string(Enum.at(l, 3))))
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 3) |> Atom.to_string())
    end)
    show(fn ->
      l = [:a]
      f = fn x -> x end
      inspect(f.(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(Keyword.get([a: 1], Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(Keyword.fetch!([a: 1], Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(Keyword.put([a: 1], Enum.at(l, 3), 2))
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 3) == :nil)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 3) |> to_string() |> String.upcase())
    end)
    show(fn ->
      l = [:a]
      inspect(Atom.to_string(Enum.at(l, 3)) == "nil")
    end)
    :ok
  end

  def atom_atom_idx() do
    show(fn ->
      m = %{"a" => :x}
      inspect(Atom.to_string(m["b"]))
    end)
    show(fn ->
      m = %{"a" => :x}
      inspect(m["b"] === nil)
    end)
    show(fn ->
      m = %{"a" => :x}
      inspect(m["b"] && :d)
    end)
    show(fn ->
      m = %{"a" => :x}
      inspect([m["b"], :b])
    end)
    show(fn ->
      m = %{"a" => :x}
      inspect(String.to_atom(Atom.to_string(m["b"])))
    end)
    show(fn ->
      m = %{"a" => :x}
      inspect(m["b"] == :nil)
    end)
    :ok
  end

  def fn_call_at() do
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 3)
      inspect(g0.(1))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 3)
      inspect(is_function(g0))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 3)
      inspect(is_nil(g0))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 3)
      inspect(if g0 do g0.(1) else 0 end)
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 3)
      inspect(case g0 do nil -> 0
        g -> g.(1) end)
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 3)
      inspect([g0] |> length())
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 3)
      inspect(g0 |> then(fn g -> g.(1) end))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 3)
      inspect(Enum.filter([1], g0))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 3)
      inspect(Enum.reduce([1], 0, fn x, a -> a + g0.(x) end))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 3)
      inspect(Enum.sort_by([1], g0))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 3)
      g = g0
      inspect(g.(1))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 3)
      inspect((g0 || fn x -> x end).(1))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 3)
      inspect(g0.(1) + 1)
    end)
    :ok
  end

  def int_collection_present_1() do
    show(fn ->
      l = [1, 2]
      inspect([Enum.at(l, 0)])
    end)
    show(fn ->
      l = [1, 2]
      inspect([Enum.at(l, 0), 1])
    end)
    show(fn ->
      l = [1, 2]
      inspect([1, Enum.at(l, 0)])
    end)
    show(fn ->
      l = [1, 2]
      inspect({Enum.at(l, 0), 1})
    end)
    show(fn ->
      l = [1, 2]
      inspect(%{"a" => Enum.at(l, 0)})
    end)
    show(fn ->
      l = [1, 2]
      inspect([Enum.at(l, 0) | [1]])
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.sum([Enum.at(l, 0), 1]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.max([Enum.at(l, 0), 1]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.min([Enum.at(l, 0), 1]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.sort([Enum.at(l, 0), 1]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.join([Enum.at(l, 0), 1], ","))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) in [1, 2])
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.take([1, 2], Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.drop([1, 2], Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at([1, 2], Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(1..Enum.at(l, 0))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.to_list(1..Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.to_list(Enum.at(l, 0)..3))
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.duplicate(0, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.map([1, 2], fn x -> x + Enum.at(l, 0) end))
    end)
    :ok
  end

  def int_collection_present_2() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.reduce([1, 2], Enum.at(l, 0), fn x, a -> x + a end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.count([Enum.at(l, 0), 1]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.filter([Enum.at(l, 0), 1], fn x -> x != nil end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.reject([Enum.at(l, 0), 1], &is_nil/1))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.chunk_every([1, 2], Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.insert_at([1], Enum.at(l, 0), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.sort([Enum.at(l, 0), 1, nil, 3]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.uniq([Enum.at(l, 0), 1, Enum.at(l, 0)]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.sum([Enum.at(l, 0)]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.sum(Enum.map([1], fn _ -> Enum.at(l, 0) end)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.get(%{"a" => 1}, "b", Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.slice([1, 2, 3], Enum.at(l, 0), 1))
    end)
    show(fn ->
      l = [1, 2]
      inspect(:timer.sleep(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(for x <- [Enum.at(l, 0), 1], do: x)
    end)
    show(fn ->
      l = [1, 2]
      inspect(for x <- [1], do: x + Enum.at(l, 0))
    end)
    :ok
  end

  def int_match_present() do
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 0) do nil -> :none
        x -> x end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 0) do 1 -> :one
        _ -> :other end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 0) do x when x > 1 -> :big
        _ -> :small end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 0) do x when is_integer(x) -> :int
        _ -> :other end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 0) do x when is_nil(x) -> :none
        _ -> :some end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 0) do x when x == nil -> :none
        _ -> :some end)
    end)
    show(fn ->
      l = [1, 2]
      x = Enum.at(l, 0)
      inspect(x)
    end)
    show(fn ->
      l = [1, 2]
      1 = Enum.at(l, 0)
      inspect(:matched)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 0) do 1 -> :one end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case {Enum.at(l, 0), 1} do {nil, _} -> :none
        {a, b} -> a + b end)
    end)
    show(fn ->
      l = [1, 2]
      y = Enum.at(l, 0)
      inspect(y + 1)
    end)
    show(fn ->
      l = [1, 2]
      {a, b} = {Enum.at(l, 0), 2}
      inspect(a + b)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 0) do x when x + 1 > 2 -> :big
        _ -> :small end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 0) do x when rem(x, 2) == 0 -> :even
        _ -> :other end)
    end)
    show(fn ->
      l = [1, 2]
      [a] = [Enum.at(l, 0)]
      inspect(a + 1)
    end)
    :ok
  end

  def int_call_present() do
    show(fn ->
      l = [1, 2]
      f = fn x -> x + 1 end
      inspect(f.(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      f = fn x -> x end
      inspect(f.(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) |> Kernel.+(1))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) |> to_string())
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) |> Integer.to_string())
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) |> inspect())
    end)
    show(fn ->
      l = [1, 2]
      inspect(then(Enum.at(l, 0), fn x -> x + 1 end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) |> then(fn x -> x end))
    end)
    show(fn ->
      l = [1, 2]
      f = &(&1 + 1)
      inspect(f.(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.map([1], fn _ -> Enum.at(l, 0) end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.map([1], fn _ -> Enum.at(l, 0) + 1 end))
    end)
    :ok
  end

  def atom_presentom_present_1() do
    show(fn ->
      l = [:a]
      inspect(Atom.to_string(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(to_string(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(inspect(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect("#{Enum.at(l, 0)}")
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 0) == :a)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 0) != :a)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 0) == nil)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 0) === nil)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 0) > :a)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 0) < :a)
    end)
    show(fn ->
      l = [:a]
      inspect(is_atom(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(is_nil(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(is_boolean(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(if Enum.at(l, 0) do 1 else 2 end)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 0) || :d)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 0) && :d)
    end)
    show(fn ->
      l = [:a]
      inspect(!Enum.at(l, 0))
    end)
    show(fn ->
      l = [:a]
      inspect(case Enum.at(l, 0) do :a -> 1
        nil -> 0
        _ -> 2 end)
    end)
    show(fn ->
      l = [:a]
      inspect(case Enum.at(l, 0) do :a -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = [:a]
      inspect(case Enum.at(l, 0) do x when is_atom(x) -> x
        _ -> :no end)
    end)
    :ok
  end

  def atom_presentom_present_2() do
    show(fn ->
      l = [:a]
      inspect(Map.get(%{a: 1}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect([Enum.at(l, 0)])
    end)
    show(fn ->
      l = [:a]
      inspect([Enum.at(l, 0), :b])
    end)
    show(fn ->
      l = [:a]
      inspect({Enum.at(l, 0), :b})
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 0) in [:a, :b])
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.join([Enum.at(l, 0), :b], ","))
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.member?([:a], Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(Atom.to_string(Enum.at(l, 0)) <> "x")
    end)
    show(fn ->
      l = [:a]
      inspect(String.to_atom(Atom.to_string(Enum.at(l, 0))))
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 0) |> Atom.to_string())
    end)
    show(fn ->
      l = [:a]
      f = fn x -> x end
      inspect(f.(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(Keyword.get([a: 1], Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(Keyword.fetch!([a: 1], Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(Keyword.put([a: 1], Enum.at(l, 0), 2))
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 0) == :nil)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 0) |> to_string() |> String.upcase())
    end)
    show(fn ->
      l = [:a]
      inspect(Atom.to_string(Enum.at(l, 0)) == "nil")
    end)
    :ok
  end

  def fn_call_present() do
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 0)
      inspect(g0.(1))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 0)
      inspect(is_function(g0))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 0)
      inspect(is_nil(g0))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 0)
      inspect(if g0 do g0.(1) else 0 end)
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 0)
      inspect(case g0 do nil -> 0
        g -> g.(1) end)
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 0)
      inspect([g0] |> length())
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 0)
      inspect(g0 |> then(fn g -> g.(1) end))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 0)
      inspect(Enum.filter([1], g0))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 0)
      inspect(Enum.reduce([1], 0, fn x, a -> a + g0.(x) end))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 0)
      inspect(Enum.sort_by([1], g0))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 0)
      g = g0
      inspect(g.(1))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 0)
      inspect((g0 || fn x -> x end).(1))
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 0)
      inspect(g0.(1) + 1)
    end)
    :ok
  end

  def main() do
    int_collection_at_1()
    int_collection_at_2()
    int_match_at()
    int_call_at()
    int_collection_idx()
    int_match_idx()
    int_call_idx()
    int_collection_get()
    int_match_get()
    int_call_get()
    int_collection_kw()
    int_match_kw()
    int_call_kw()
    int_collection_kwget()
    int_match_kwget()
    int_call_kwget()
    int_collection_find()
    int_match_find()
    int_call_find()
    int_collection_first()
    int_match_first()
    int_call_first()
    int_collection_var()
    int_match_var()
    int_call_var()
    int_collection_lit()
    int_match_lit()
    int_call_lit()
    atom_atom_at_1()
    atom_atom_at_2()
    atom_atom_idx()
    fn_call_at()
    int_collection_present_1()
    int_collection_present_2()
    int_match_present()
    int_call_present()
    atom_presentom_present_1()
    atom_presentom_present_2()
    fn_call_present()
  end
end

Main.main()
