defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def str_collection_at_1() do
    show(fn ->
      l = ["a"]
      inspect([Enum.at(l, 3)])
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.pop(%{"a" => 1}, Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.pop(%{"a" => 1}, Enum.at(l, 3), 0))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.get(%{"a" => 1}, Enum.at(l, 3), 0))
    end)
    show(fn ->
      l = ["a"]
      inspect(MapSet.delete(MapSet.new(["a"]), Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) in MapSet.new(["a"]))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.member?(MapSet.new(["a"]), Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(List.delete(["a", "b"], Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      k = Enum.at(l, 3)
      inspect(Map.get(%{"a" => 1}, k))
    end)
    show(fn ->
      l = ["a"]
      inspect([Enum.at(l, 3), "a"])
    end)
    show(fn ->
      l = ["a"]
      inspect({Enum.at(l, 3), "a"})
    end)
    show(fn ->
      l = ["a"]
      inspect(%{"k" => Enum.at(l, 3)})
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.get(%{"a" => 1}, Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.fetch!(%{"a" => 1}, Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.fetch(%{"a" => 1}, Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.has_key?(%{"a" => 1}, Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.delete(%{"a" => 1}, Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      m2 = %{"a" => 1}
      inspect(m2[Enum.at(l, 3)])
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) in ["a", "b"])
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.member?(["a"], Enum.at(l, 3)))
    end)
    :ok
  end

  def str_collection_at_2() do
    show(fn ->
      l = ["a"]
      inspect(Enum.filter([Enum.at(l, 3), "a"], fn x -> x end))
    end)
    show(fn ->
      l = ["a"]
      inspect(MapSet.member?(MapSet.new(["a"]), Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map_join([Enum.at(l, 3), "a"], fn x -> x end))
    end)
    :ok
  end

  def str_match_at() do
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 3) do x when is_binary(x) -> x
        _ -> "no" end)
    end)
    show(fn ->
      l = ["a"]
      "a" = Enum.at(l, 3)
      inspect(:matched)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 3) do "" -> 0
        nil -> -1
        _ -> 1 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 3) do x when x == "a" -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(cond do Enum.at(l, 3) == "a" -> 1
        Enum.at(l, 3) == nil -> 0
        true -> 2 end)
    end)
    :ok
  end

  def str_match_idx() do
    show(fn ->
      m = %{"a" => "x"}
      inspect(case m["b"] do x when x == "a" -> 1
        _ -> 2 end)
    end)
    :ok
  end

  def str_match_find() do
    show(fn ->
      l = ["a"]
      inspect(case Enum.find(l, fn x -> x == "z" end) do x when x == "a" -> 1
        _ -> 2 end)
    end)
    :ok
  end

  def str_collection_present_1() do
    show(fn ->
      l = ["a"]
      inspect(Map.pop(%{"a" => 1}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.pop(%{"a" => 1}, Enum.at(l, 0), 0))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.get(%{"a" => 1}, Enum.at(l, 0), 0))
    end)
    show(fn ->
      l = ["a"]
      inspect(MapSet.delete(MapSet.new(["a"]), Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) in MapSet.new(["a"]))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.member?(MapSet.new(["a"]), Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(List.delete(["a", "b"], Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.put(%{"x" => "y"}, "k", Enum.at(l, 0)) |> map_size())
    end)
    show(fn ->
      l = ["a"]
      k = Enum.at(l, 0)
      inspect(Map.get(%{"a" => 1}, k))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.put(%{"x" => "y"}, "k", Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.put(%{"x" => "y"}, Enum.at(l, 0), "v"))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.get(%{"a" => 1}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.fetch!(%{"a" => 1}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.fetch(%{"a" => 1}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.has_key?(%{"a" => 1}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.delete(%{"a" => 1}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      m2 = %{"a" => 1}
      inspect(m2[Enum.at(l, 0)])
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) in ["a", "b"])
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.member?(["a"], Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.uniq([Enum.at(l, 0), Enum.at(l, 0)]))
    end)
    :ok
  end

  def str_collection_present_2() do
    show(fn ->
      l = ["a"]
      inspect(MapSet.member?(MapSet.new(["a"]), Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.get(%{"a" => "x"}, "z", Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map_join([Enum.at(l, 0), "a"], fn x -> x end))
    end)
    :ok
  end

  def main() do
    str_collection_at_1()
    str_collection_at_2()
    str_match_at()
    str_match_idx()
    str_match_find()
    str_collection_present_1()
    str_collection_present_2()
  end
end

Main.main()
