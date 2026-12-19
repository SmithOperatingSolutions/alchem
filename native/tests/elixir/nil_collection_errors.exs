defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def list_list_at_1() do
    show(fn ->
      l = [[1]]
      inspect(Enum.map(Enum.at(l, 3), fn x -> x end))
    end)
    show(fn ->
      l = [[1]]
      inspect(length(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.count(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(hd(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 3) ++ [1])
    end)
    show(fn ->
      l = [[1]]
      inspect(List.first(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.last(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.member?(Enum.at(l, 3), 1))
    end)
    show(fn ->
      l = [[1]]
      [h | _] = Enum.at(l, 3)
      inspect(h)
    end)
    show(fn ->
      l = [[1]]
      inspect(case Enum.at(l, 3) do [] -> 0
        [h | _] -> h
        nil -> -1 end)
    end)
    show(fn ->
      l = [[1]]
      inspect(case Enum.at(l, 3) do [h | _] -> h
        _ -> 0 end)
    end)
    show(fn ->
      l = [[1]]
      inspect(case Enum.at(l, 3) do [] -> 0
        [h | _] -> h end)
    end)
    show(fn ->
      l = [[1]]
      inspect(List.flatten(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(inspect(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 3) == [])
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 3) == nil)
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.concat([1], Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.delete(Enum.at(l, 3), 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.insert_at(Enum.at(l, 3), 0, 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.delete_at(Enum.at(l, 3), 0))
    end)
    :ok
  end

  def list_list_at_2() do
    show(fn ->
      l = [[1]]
      inspect(List.replace_at(Enum.at(l, 3), 0, 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 3) || [])
    end)
    show(fn ->
      l = [[1]]
      inspect((Enum.at(l, 3) || []) ++ [1])
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.map_join(Enum.at(l, 3), ",", fn x -> x end))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.to_string(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.with_index(Enum.at(l, 3), 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.foldl(Enum.at(l, 3), 0, fn x, a -> x + a end))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.starts_with?(Enum.at(l, 3), [1]))
    end)
    show(fn ->
      l = [[1]]
      inspect(String.split("a b") ++ Enum.map(Enum.at(l, 3), &Integer.to_string/1))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.last(Enum.at(l, 3), 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.member?([[1]], Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect([Enum.at(l, 3)])
    end)
    show(fn ->
      l = [[1]]
      inspect({Enum.at(l, 3), 1})
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.count([Enum.at(l, 3), [1]]))
    end)
    :ok
  end

  def tuple_tuple_at() do
    show(fn ->
      l = [{1, 2}]
      inspect(elem(Enum.at(l, 3), 0))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(tuple_size(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [{1, 2}]
      {a, b} = Enum.at(l, 3)
      inspect(a + b)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(case Enum.at(l, 3) do {a, _} -> a
        nil -> 0 end)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(case Enum.at(l, 3) do {a, _} -> a end)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Tuple.to_list(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(inspect(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.at(l, 3) == {1, 2})
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.at(l, 3) == nil)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.at(l, 3) || {0, 0})
    end)
    show(fn ->
      l = [{1, 2}]
      inspect([Enum.at(l, 3)])
    end)
    show(fn ->
      l = [{1, 2}]
      inspect({Enum.at(l, 3), 1})
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(case Enum.at(l, 3) do x when is_tuple(x) -> 1
        _ -> 0 end)
    end)
    show(fn ->
      l = [{1, 2}]
      f = fn {a, b} -> a + b end
      inspect(f.(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.map([Enum.at(l, 3)], fn {a, b} -> a + b end))
    end)
    show(fn ->
      l = [{"a", 1}]
      inspect(Enum.member?(%{"a" => 1}, Enum.at(l, 3)))
    end)
    :ok
  end

  def map_map_at_1() do
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.get(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 3)["a"])
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.get(Enum.at(l, 3), "a", 0))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.put(Enum.at(l, 3), "b", 2))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.keys(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(map_size(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.has_key?(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.fetch(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.fetch!(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.delete(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.map(Enum.at(l, 3), fn {k, v} -> {k, v} end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      %{"a" => x} = Enum.at(l, 3)
      inspect(x)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(case Enum.at(l, 3) do %{"a" => x} -> x
        _ -> 0 end)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(case Enum.at(l, 3) do %{"a" => x} -> x
        nil -> -1 end)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(case Enum.at(l, 3) do %{"a" => x} -> x end)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.update!(Enum.at(l, 3), "a", fn x -> x + 1 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(is_map(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(is_nil(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(inspect(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 3) || %{})
    end)
    :ok
  end

  def map_map_at_2() do
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.get(Enum.at(l, 3) || %{}, "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.pop(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.filter(Enum.at(l, 3), fn {_, v} -> v > 0 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.equal?(Enum.at(l, 3), %{}))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 3) |> Map.get("a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      f = fn m -> Map.get(m, "a") end
      inspect(f.(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      f = fn %{"a" => x} -> x end
      inspect(f.(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect([Enum.at(l, 3)])
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect({Enum.at(l, 3), 1})
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.map([Enum.at(l, 3)], fn m -> Map.get(m, "a") end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(with %{"a" => x} <- Enum.at(l, 3) do x else _ -> :no end)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(case Enum.at(l, 3) do x when map_size(x) > 0 -> 1
        _ -> 0 end)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.reject(Enum.at(l, 3), fn {_, v} -> v > 0 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.member?(Enum.at(l, 3), {"a", 1}))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 3)["a"] + 1)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect((Enum.at(l, 3)["a"] || 0) + 1)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.get(Enum.at(l, 3), "a") + 1)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.max_by(Enum.at(l, 3), fn {_, v} -> v end))
    end)
    :ok
  end

  def map_map_idx() do
    show(fn ->
      m = %{"a" => %{"b" => 1}}
      inspect(Kernel.map_size(m["z"]))
    end)
    :ok
  end

  def list_list_present() do
    show(fn ->
      l = [[1]]
      inspect([1] ++ Enum.at(l, 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.empty?(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.member?(Enum.at(l, 0), 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.delete(Enum.at(l, 0), 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.delete_at(Enum.at(l, 0), 0))
    end)
    show(fn ->
      l = [[1]]
      inspect([0 | Enum.at(l, 0)])
    end)
    show(fn ->
      l = [[1]]
      inspect(MapSet.new(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.map_join(Enum.at(l, 0), ",", fn x -> x end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(Enum.at(l, 0), 0, 9))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.member?([[1]], Enum.at(l, 0)))
    end)
    :ok
  end

  def tuple_tuple_present() do
    show(fn ->
      l = [{1, 2}]
      f = fn {a, b} -> a + b end
      inspect(f.(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.map([Enum.at(l, 0)], fn x -> x end))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.map([Enum.at(l, 0)], fn {a, b} -> a + b end))
    end)
    show(fn ->
      l = [{"a", 1}]
      inspect(Enum.member?(%{"a" => 1}, Enum.at(l, 0)))
    end)
    :ok
  end

  def map_map_present() do
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.get(Enum.at(l, 0), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.get(Enum.at(l, 0), "a", 0))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.put(Enum.at(l, 0), "b", 2))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.has_key?(Enum.at(l, 0), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.fetch(Enum.at(l, 0), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.fetch!(Enum.at(l, 0), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.delete(Enum.at(l, 0), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.get(Enum.at(l, 0) || %{}, "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.drop(Enum.at(l, 0), ["a"]))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.pop(Enum.at(l, 0), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 0) |> Map.get("a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      f = fn m -> Map.get(m, "a") end
      inspect(f.(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.map([Enum.at(l, 0)], fn m -> Map.get(m, "a") end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.member?(Enum.at(l, 0), {"a", 1}))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.get(Enum.at(l, 0), "a") + 1)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.all?(Enum.at(l, 0), fn {_, v} -> v > 0 end))
    end)
    :ok
  end

  def main() do
    list_list_at_1()
    list_list_at_2()
    tuple_tuple_at()
    map_map_at_1()
    map_map_at_2()
    map_map_idx()
    list_list_present()
    tuple_tuple_present()
    map_map_present()
  end
end

Main.main()
