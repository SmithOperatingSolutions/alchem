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
      inspect(Enum.at(l, 5) in 1..3)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.member?(1..3, Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.get(%{1 => "x"}, Enum.at(l, 5), "d"))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.has_key?(%{1 => 2}, Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.delete(%{1 => 2}, Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.fetch(%{1 => 2}, Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      m2 = %{1 => 2}
      inspect(m2[Enum.at(l, 5)])
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) + length([1, 2]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) * String.length("ab") + 1)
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
      inspect(Enum.join([Enum.at(l, 5), 1], ","))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.map_join([Enum.at(l, 5), 1], ",", fn x -> x end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.member?([1], Enum.at(l, 5)))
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
    :ok
  end

  def int_collection_at_2() do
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
      inspect(List.delete([1, 2], Enum.at(l, 5)))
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
      inspect(Map.get(%{1 => 2}, Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.fetch!(%{1 => 2}, Enum.at(l, 5)))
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
      inspect(Enum.map_join([Enum.at(l, 5), 1], fn x -> x end))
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
      inspect(with x when x + 1 > 2 <- Enum.at(l, 5) do
        :big
        else
        _ -> :small
        end)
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
      inspect(case Enum.at(l, 5) do x when x == nil -> :none
        _ -> :some end)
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
      inspect(then(Enum.at(l, 5), fn x -> x + 1 end))
    end)
    :ok
  end

  def int_match_idx() do
    show(fn ->
      m = %{"a" => 1}
      inspect(case m["b"] do nil -> :none
        x -> x end)
    end)
    :ok
  end

  def int_match_get() do
    show(fn ->
      m = %{"a" => 1}
      inspect(case Map.get(m, "b") do nil -> :none
        x -> x end)
    end)
    :ok
  end

  def int_match_kw() do
    show(fn ->
      kw = [a: 1]
      inspect(case kw[:b] do nil -> :none
        x -> x end)
    end)
    :ok
  end

  def int_match_kwget() do
    show(fn ->
      kw = [a: 1]
      inspect(case Keyword.get(kw, :b) do nil -> :none
        x -> x end)
    end)
    :ok
  end

  def int_match_find() do
    show(fn ->
      l = [1, 2]
      inspect(case Enum.find(l, fn x -> x > 5 end) do nil -> :none
        x -> x end)
    end)
    :ok
  end

  def int_match_first() do
    show(fn ->
      l = [1, 2]
      inspect(case List.first(Enum.drop(l, 5)) do nil -> :none
        x -> x end)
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
      inspect(Keyword.delete([a: 1], Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(Keyword.has_key?([a: 1], Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(Keyword.pop([a: 1], Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(Map.get(%{a: 1, nil: 2}, Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(Map.has_key?(%{a: 1}, Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(Map.delete(%{a: 1}, Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.map_join([Enum.at(l, 3), :b], ",", fn x -> x end))
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.join([Enum.at(l, 3), :b], ","))
    end)
    show(fn ->
      l = [:a]
      inspect(to_string(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 3) != :a)
    end)
    show(fn ->
      l = [:a]
      inspect(is_atom(Enum.at(l, 3)))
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
      inspect(Map.get(%{a: 1}, Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect(Map.fetch!(%{a: 1}, Enum.at(l, 3)))
    end)
    show(fn ->
      l = [:a]
      inspect([Enum.at(l, 3)])
    end)
    show(fn ->
      l = [:a]
      inspect([Enum.at(l, 3), :b])
    end)
    :ok
  end

  def atom_atom_at_2() do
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
      inspect(Enum.member?([:a], Enum.at(l, 3)))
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
    show(fn ->
      l = [:a]
      inspect(Enum.map_join([Enum.at(l, 3), :b], fn x -> x end))
    end)
    show(fn ->
      inspect(Enum.map_join([nil, :b], fn x -> x end))
    end)
    show(fn ->
      inspect(Enum.map_join([nil, :b], "-", fn x -> x end))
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
    :ok
  end

  def int_collection_present() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) in 1..3)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.member?(1..3, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.get(%{1 => "x"}, Enum.at(l, 0), "d"))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.has_key?(%{1 => 2}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.delete(%{1 => 2}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.fetch(%{1 => 2}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      m2 = %{1 => 2}
      inspect(m2[Enum.at(l, 0)])
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) + length([1, 2]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) * String.length("ab") + 1)
    end)
    show(fn ->
      l = [1, 2]
      inspect([0] ++ [Enum.at(l, 0)])
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.map_join([Enum.at(l, 0), 1], ",", fn x -> x end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.member?([1], Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) in [1, 2])
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.put(%{"x" => 1}, "k", Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.delete([1, 2], Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.get(%{1 => 2}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.fetch!(%{1 => 2}, Enum.at(l, 0)))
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
      inspect(Enum.map_join([Enum.at(l, 0), 1], fn x -> x end))
    end)
    :ok
  end

  def int_match_present() do
    show(fn ->
      l = [1, 2]
      inspect(with x when x + 1 > 2 <- Enum.at(l, 0) do
        :big
        else
        _ -> :small
        end)
    end)
    :ok
  end

  def atom_presentom_present() do
    show(fn ->
      l = [:a]
      inspect(Keyword.has_key?([a: 1], Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(Map.get(%{a: 1, nil: 2}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(Map.has_key?(%{a: 1}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(Map.delete(%{a: 1}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.map_join([Enum.at(l, 0), :b], ",", fn x -> x end))
    end)
    show(fn ->
      l = [:a]
      inspect(Map.get(%{a: 1}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(Map.fetch!(%{a: 1}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 0) in [:a, :b])
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.member?([:a], Enum.at(l, 0)))
    end)
    show(fn ->
      l = [:a]
      inspect(Enum.at(l, 0) == :nil)
    end)
    :ok
  end

  def atom_atom_present() do
    show(fn ->
      l = [:a]
      inspect(Enum.map_join([Enum.at(l, 0), :b], fn x -> x end))
    end)
    :ok
  end

  def main() do
    int_collection_at_1()
    int_collection_at_2()
    int_match_at()
    int_call_at()
    int_match_idx()
    int_match_get()
    int_match_kw()
    int_match_kwget()
    int_match_find()
    int_match_first()
    atom_atom_at_1()
    atom_atom_at_2()
    fn_call_at()
    int_collection_present()
    int_match_present()
    atom_presentom_present()
    atom_atom_present()
  end
end

Main.main()
