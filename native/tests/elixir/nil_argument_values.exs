defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def int_collection_at() do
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
      inspect(Enum.sum([Enum.at(l, 5), 1]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.join([Enum.at(l, 5), 1], ","))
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
      inspect(List.duplicate(0, Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.filter([Enum.at(l, 5), 1], fn x -> x != nil end))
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
      inspect(Enum.slice([1, 2, 3], Enum.at(l, 5), 1))
    end)
    show(fn ->
      l = [1, 2]
      inspect(:timer.sleep(Enum.at(l, 5)))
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
      1 = Enum.at(l, 5)
      inspect(:matched)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 5) do 1 -> :one end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(case Enum.at(l, 5) do x when x + 1 > 2 -> :big
        _ -> :small end)
    end)
    :ok
  end

  def int_call_at() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) |> Integer.to_string())
    end)
    :ok
  end

  def int_match_idx() do
    show(fn ->
      m = %{"a" => 1}
      inspect(case m["b"] do x when x > 1 -> :big
        _ -> :small end)
    end)
    :ok
  end

  def int_match_get() do
    show(fn ->
      m = %{"a" => 1}
      inspect(case Map.get(m, "b") do x when x > 1 -> :big
        _ -> :small end)
    end)
    :ok
  end

  def int_match_kw() do
    show(fn ->
      kw = [a: 1]
      inspect(case kw[:b] do x when x > 1 -> :big
        _ -> :small end)
    end)
    :ok
  end

  def int_match_kwget() do
    show(fn ->
      kw = [a: 1]
      inspect(case Keyword.get(kw, :b) do x when x > 1 -> :big
        _ -> :small end)
    end)
    :ok
  end

  def int_match_find() do
    show(fn ->
      l = [1, 2]
      inspect(case Enum.find(l, fn x -> x > 5 end) do x when x > 1 -> :big
        _ -> :small end)
    end)
    :ok
  end

  def int_match_first() do
    show(fn ->
      l = [1, 2]
      inspect(case List.first(Enum.drop(l, 5)) do x when x > 1 -> :big
        _ -> :small end)
    end)
    :ok
  end

  def atom_atom_at() do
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
      inspect(Enum.at(l, 3) == :a)
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 3) != :a)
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
      inspect(case Enum.at(l, 3) do :a -> 1
        nil -> 0
        _ -> 2 end)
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
      inspect(Enum.join([Enum.at(l, 3), :b], ","))
    end)
    show(fn ->
      l = [:a]
      inspect(Atom.to_string(Enum.at(l, 3)) <> "x")
    end)
    show(fn ->
      l = [:a]
      inspect(Keyword.fetch!([a: 1], Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(Keyword.put([a: 1], Enum.at(l, 3), 2))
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
      inspect([g0] |> length())
    end)
    show(fn ->
      l = [fn x -> x + 1 end]
      g0 = Enum.at(l, 3)
      inspect(Enum.sort_by([1], g0))
    end)
    :ok
  end

  def int_collection_present() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.sum([Enum.at(l, 0), 1]))
    end)
    :ok
  end

  def int_match_present() do
    show(fn ->
      l = [1, 2]
      {a, b} = {Enum.at(l, 0), 2}
      inspect(a + b)
    end)
    :ok
  end

  def atom_presentom_present() do
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 0) === nil)
    end)
    :ok
  end

  def main() do
    int_collection_at()
    int_match_at()
    int_call_at()
    int_match_idx()
    int_match_get()
    int_match_kw()
    int_match_kwget()
    int_match_find()
    int_match_first()
    atom_atom_at()
    fn_call_at()
    int_collection_present()
    int_match_present()
    atom_presentom_present()
  end
end

Main.main()
