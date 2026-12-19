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
      inspect(tl(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 3) ++ [1])
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 3) -- [1])
    end)
    show(fn ->
      l = [[1]]
      inspect([1] -- Enum.at(l, 3))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.sum(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(Enum.at(l, 3), 0))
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
      inspect(Enum.reverse(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.join(Enum.at(l, 3), ","))
    end)
    show(fn ->
      l = [[1]]
      inspect(for x <- Enum.at(l, 3), do: x)
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.empty?(Enum.at(l, 3)))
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
    :ok
  end

  def list_list_at_2() do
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
      inspect(Enum.filter(Enum.at(l, 3), fn x -> x > 0 end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.reduce(Enum.at(l, 3), 0, fn x, a -> x + a end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.sort(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.zip(Enum.at(l, 3), [1]))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.zip([1], Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.with_index(Enum.at(l, 3)))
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
      inspect(is_list(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(is_nil(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.concat(Enum.at(l, 3), [1]))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.concat([1], Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.take(Enum.at(l, 3), 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.drop(Enum.at(l, 3), 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.into(Enum.at(l, 3), []))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.uniq(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 3) |> Enum.map(fn x -> x end))
    end)
    :ok
  end

  def list_list_at_3() do
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 3) |> length())
    end)
    show(fn ->
      l = [[1]]
      inspect(List.delete(Enum.at(l, 3), 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.max(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.min(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.find(Enum.at(l, 3), fn x -> x > 0 end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.to_list(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.insert_at(Enum.at(l, 3), 0, 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.delete_at(Enum.at(l, 3), 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.replace_at(Enum.at(l, 3), 0, 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(if Enum.at(l, 3) do length(Enum.at(l, 3)) else 0 end)
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 3) || [])
    end)
    show(fn ->
      l = [[1]]
      inspect(length(Enum.at(l, 3) || []))
    end)
    show(fn ->
      l = [[1]]
      inspect((Enum.at(l, 3) || []) ++ [1])
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.sum(Enum.at(l, 3) || []))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.frequencies(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.group_by(Enum.at(l, 3), fn x -> x end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.chunk_every(Enum.at(l, 3), 2))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.slice(Enum.at(l, 3), 0, 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.split(Enum.at(l, 3), 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.map_join(Enum.at(l, 3), ",", fn x -> x end))
    end)
    :ok
  end

  def list_list_at_4() do
    show(fn ->
      l = [[1]]
      inspect(Enum.min_max(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.dedup(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.to_string(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.product(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.sort_by(Enum.at(l, 3), fn x -> x end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.with_index(Enum.at(l, 3), 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.reduce(Enum.at(l, 3), fn x, a -> x + a end))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.foldl(Enum.at(l, 3), 0, fn x, a -> x + a end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.fetch(Enum.at(l, 3), 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.fetch!(Enum.at(l, 3), 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.starts_with?(Enum.at(l, 3), [1]))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.scan(Enum.at(l, 3), fn x, a -> x + a end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.take_while(Enum.at(l, 3), fn x -> x > 0 end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.split_with(Enum.at(l, 3), fn x -> x > 0 end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.flat_map(Enum.at(l, 3), fn x -> [x] end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.intersperse(Enum.at(l, 3), 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.zip_with(Enum.at(l, 3), [1], fn a, b -> a + b end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.count(Enum.at(l, 3), fn x -> x > 0 end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.reject(Enum.at(l, 3), fn x -> x > 0 end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.map(Enum.at(l, 3), &(&1 + 1)))
    end)
    :ok
  end

  def list_list_at_5() do
    show(fn ->
      l = [[1]]
      inspect(Enum.sum(Enum.map(Enum.at(l, 3), fn x -> x end)))
    end)
    show(fn ->
      l = [[1]]
      inspect(String.split("a b") ++ Enum.map(Enum.at(l, 3), &Integer.to_string/1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Kernel.length(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.each(Enum.at(l, 3), fn _ -> :ok end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.find_index(Enum.at(l, 3), fn x -> x == 1 end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.max_by(Enum.at(l, 3), fn x -> x end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.unzip(Enum.map(Enum.at(l, 3), fn x -> {x, x} end)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.map(Enum.at(l, 3), fn x -> x end) |> Enum.sum())
    end)
    show(fn ->
      l = [[1]]
      inspect(List.last(Enum.at(l, 3), 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.first(Enum.at(l, 3), 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.join(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.take(Enum.at(l, 3), -1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.reverse(Enum.at(l, 3), [1]))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(Enum.at(l, 3), 0, 9))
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
    show(fn ->
      l = [[1]]
      inspect(case Enum.at(l, 3) do [a, b] -> a + b
        _ -> 0 end)
    end)
    show(fn ->
      l = [[1]]
      inspect(case Enum.at(l, 3) do x when is_list(x) -> length(x)
        _ -> -1 end)
    end)
    show(fn ->
      l = [[1]]
      inspect(case Enum.at(l, 3) do x when length(x) > 0 -> 1
        _ -> -1 end)
    end)
    :ok
  end

  def list_list_at_6() do
    show(fn ->
      l = [[1]]
      inspect(case Enum.at(l, 3) do x when hd(x) > 0 -> 1
        _ -> -1 end)
    end)
    show(fn ->
      l = [[1]]
      [a, b] = Enum.at(l, 3)
      inspect(a + b)
    end)
    show(fn ->
      l = [[1]]
      inspect(for x <- Enum.at(l, 3), x > 0, do: x * 2)
    end)
    show(fn ->
      l = [[1]]
      inspect(for x <- [1], y <- Enum.at(l, 3), do: x + y)
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.map(Enum.at(l, 3), fn x -> x end) == [])
    end)
    :ok
  end

  def list_list_idx() do
    show(fn ->
      m = %{"a" => [1]}
      inspect(Enum.map(m["b"], fn x -> x end))
    end)
    show(fn ->
      m = %{"a" => [1]}
      inspect(case m["b"] do [h | _] -> h
        _ -> 0 end)
    end)
    show(fn ->
      m = %{"a" => [1]}
      inspect(length(m["b"] || []))
    end)
    show(fn ->
      m = %{"a" => [1]}
      inspect(Enum.sort_by(m["b"], fn x -> x end))
    end)
    show(fn ->
      m = %{"a" => [1]}
      inspect(Enum.each(m["b"], fn _ -> :ok end))
    end)
    show(fn ->
      m = %{"a" => [1]}
      [a, b] = m["b"]
      inspect(a + b)
    end)
    :ok
  end

  def tuple_tuple_at_1() do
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
      inspect(case Enum.at(l, 3) do {a, _} -> a
        _ -> 0 end)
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
      inspect(put_elem(Enum.at(l, 3), 0, 1))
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
      inspect(is_tuple(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(is_nil(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(if Enum.at(l, 3) do elem(Enum.at(l, 3), 0) else 0 end)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.at(l, 3) || {0, 0})
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(elem(Enum.at(l, 3) || {0, 0}, 0))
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
      inspect(Tuple.insert_at(Enum.at(l, 3), 0, 1))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Tuple.delete_at(Enum.at(l, 3), 0))
    end)
    :ok
  end

  def tuple_tuple_at_2() do
    show(fn ->
      l = [{1, 2}]
      inspect(Tuple.product(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Tuple.sum(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(case Enum.at(l, 3) do x when is_tuple(x) -> 1
        _ -> 0 end)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(case Enum.at(l, 3) do x when tuple_size(x) == 2 -> 1
        _ -> 0 end)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(case Enum.at(l, 3) do x when elem(x, 0) == 1 -> 1
        _ -> 0 end)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.at(l, 3) |> elem(0))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.map([Enum.at(l, 3)], fn x -> x end))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.at(l, 3) > {1, 2})
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.at(l, 3) < {1, 2})
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Kernel.elem(Enum.at(l, 3), 1))
    end)
    :ok
  end

  def tuple_tuple_idx() do
    show(fn ->
      m = %{"a" => {1, 2}}
      inspect(elem(m["b"], 0))
    end)
    show(fn ->
      m = %{"a" => {1, 2}}
      inspect(Tuple.to_list(m["b"]))
    end)
    show(fn ->
      m = %{"a" => {1, 2}}
      inspect(is_nil(m["b"]))
    end)
    show(fn ->
      m = %{"a" => {1, 2}}
      inspect(Tuple.insert_at(m["b"], 0, 1))
    end)
    show(fn ->
      m = %{"a" => {1, 2}}
      inspect(case m["b"] do x when tuple_size(x) == 2 -> 1
        _ -> 0 end)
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
      inspect(Map.values(Enum.at(l, 3)))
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
      inspect(Map.merge(Enum.at(l, 3), %{"z" => 1}))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.merge(%{"z" => 1}, Enum.at(l, 3)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.delete(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.to_list(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.map(Enum.at(l, 3), fn {k, v} -> {k, v} end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.count(Enum.at(l, 3)))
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
    :ok
  end

  def map_map_at_2() do
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.update(Enum.at(l, 3), "a", 0, fn x -> x + 1 end))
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
      inspect(Enum.at(l, 3) == %{})
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 3) == nil)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(if Enum.at(l, 3) do map_size(Enum.at(l, 3)) else 0 end)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 3) || %{})
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.get(Enum.at(l, 3) || %{}, "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(map_size(Enum.at(l, 3) || %{}))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.new(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.put_new(Enum.at(l, 3), "b", 1))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.take(Enum.at(l, 3), ["a"]))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.drop(Enum.at(l, 3), ["a"]))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.pop(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.split(Enum.at(l, 3), ["a"]))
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
      inspect(Enum.into(Enum.at(l, 3), %{}))
    end)
    :ok
  end

  def map_map_at_3() do
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.to_list(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(for {k, v} <- Enum.at(l, 3), do: {k, v})
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.reduce(Enum.at(l, 3), 0, fn {_, v}, a -> a + v end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 3) |> Map.get("a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 3) |> Map.keys() |> length())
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
      inspect(Enum.map([Enum.at(l, 3)], fn m -> m["a"] end))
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
      inspect(case Enum.at(l, 3) do x when is_map(x) -> 1
        _ -> 0 end)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(case Enum.at(l, 3) do x when map_size(x) > 0 -> 1
        _ -> 0 end)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.get_lazy(Enum.at(l, 3), "a", fn -> 0 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.replace(Enum.at(l, 3), "a", 3))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.reject(Enum.at(l, 3), fn {_, v} -> v > 0 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.from_keys(Map.keys(Enum.at(l, 3)), 0))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.sort(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.empty?(Enum.at(l, 3)))
    end)
    :ok
  end

  def map_map_at_4() do
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.member?(Enum.at(l, 3), {"a", 1}))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.intersect(Enum.at(l, 3), %{"a" => 5}))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.sum(Map.values(Enum.at(l, 3))))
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
      inspect(Enum.find(Enum.at(l, 3), fn {_, v} -> v > 0 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.filter(Enum.at(l, 3), fn {_, v} -> v > 0 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Kernel.map_size(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.max_by(Enum.at(l, 3), fn {_, v} -> v end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.min_by(Enum.at(l, 3), fn {_, v} -> v end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.sort_by(Enum.at(l, 3), fn {_, v} -> v end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.group_by(Enum.at(l, 3), fn {_, v} -> v end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.any?(Enum.at(l, 3), fn {_, v} -> v > 0 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.all?(Enum.at(l, 3), fn {_, v} -> v > 0 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.map(Enum.at(l, 3), fn {k, _} -> k end) |> Enum.join(","))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.flat_map(Enum.at(l, 3), fn {k, v} -> [k, v] end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.merge(Enum.at(l, 3), Enum.at(l, 3)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.zip(Enum.at(l, 3), [1]))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.with_index(Enum.at(l, 3)))
    end)
    :ok
  end

  def map_map_at_5() do
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(Enum.at(l, 3), 0))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.take(Enum.at(l, 3), 1))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.join(Map.keys(Enum.at(l, 3)), ","))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.keys(Enum.at(l, 3)) ++ ["z"])
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(map_size(Enum.at(l, 3)) + 1)
    end)
    :ok
  end

  def map_map_idx() do
    show(fn ->
      m = %{"a" => %{"b" => 1}}
      inspect(Map.get(m["z"], "a"))
    end)
    show(fn ->
      m = %{"a" => %{"b" => 1}}
      inspect(m["z"] |> Map.get("a"))
    end)
    show(fn ->
      m = %{"a" => %{"b" => 1}}
      inspect(Map.get_lazy(m["z"], "a", fn -> 0 end))
    end)
    show(fn ->
      m = %{"a" => %{"b" => 1}}
      inspect(Kernel.map_size(m["z"]))
    end)
    show(fn ->
      m = %{"a" => %{"b" => 1}}
      inspect(map_size(m["z"]) + 1)
    end)
    :ok
  end

  def kwl_keyword_idx_1() do
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.get(m["b"], :a))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.fetch!(m["b"], :a))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.put(m["b"], :b, 2))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.keys(m["b"]))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.has_key?(m["b"], :a))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.get(m["b"], :a, 0))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.merge(m["b"], [c: 3]))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.merge([c: 3], m["b"]))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.delete(m["b"], :a))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.values(m["b"]))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.fetch(m["b"], :a))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(length(m["b"]))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Enum.map(m["b"], fn {k, v} -> {k, v} end))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(m["b"] == nil)
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(m["b"] || [])
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.get(m["b"] || [], :a))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.pop(m["b"], :a))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.take(m["b"], [:a]))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.put_new(m["b"], :z, 1))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.update(m["b"], :a, 0, fn x -> x + 1 end))
    end)
    :ok
  end

  def kwl_keyword_idx_2() do
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.to_list(m["b"]))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.validate!(m["b"], [:a]))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(for {k, v} <- m["b"], do: {k, v})
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(case m["b"] do [a: x] -> x
        _ -> 0 end)
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(String.split("a b", " ", m["b"]))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.new(m["b"]))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Enum.into(m["b"], %{}))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.get_values(m["b"], :a))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.drop(m["b"], [:a]))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.split(m["b"], [:a]))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.equal?(m["b"], [a: 1]))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.filter(m["b"], fn {_, v} -> v > 0 end))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.pop_first(m["b"], :a))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.replace(m["b"], :a, 2))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.get_lazy(m["b"], :a, fn -> 0 end))
    end)
    show(fn ->
      m = %{"a" => [a: 1]}
      inspect(Keyword.delete_first(m["b"], :a))
    end)
    :ok
  end

  def list_list_present_1() do
    show(fn ->
      l = [[1]]
      inspect(Enum.map(Enum.at(l, 0), fn x -> x end))
    end)
    show(fn ->
      l = [[1]]
      inspect(length(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.count(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(hd(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(tl(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 0) ++ [1])
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 0) -- [1])
    end)
    show(fn ->
      l = [[1]]
      inspect([1] -- Enum.at(l, 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.sum(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(Enum.at(l, 0), 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.first(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.last(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.reverse(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.join(Enum.at(l, 0), ","))
    end)
    show(fn ->
      l = [[1]]
      inspect(for x <- Enum.at(l, 0), do: x)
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
      [h | _] = Enum.at(l, 0)
      inspect(h)
    end)
    show(fn ->
      l = [[1]]
      inspect(case Enum.at(l, 0) do [] -> 0
        [h | _] -> h
        nil -> -1 end)
    end)
    show(fn ->
      l = [[1]]
      inspect(case Enum.at(l, 0) do [h | _] -> h
        _ -> 0 end)
    end)
    :ok
  end

  def list_list_present_2() do
    show(fn ->
      l = [[1]]
      inspect(case Enum.at(l, 0) do [] -> 0
        [h | _] -> h end)
    end)
    show(fn ->
      l = [[1]]
      inspect(List.flatten(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.filter(Enum.at(l, 0), fn x -> x > 0 end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.reduce(Enum.at(l, 0), 0, fn x, a -> x + a end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.sort(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.zip(Enum.at(l, 0), [1]))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.zip([1], Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.with_index(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(inspect(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 0) == [])
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 0) == nil)
    end)
    show(fn ->
      l = [[1]]
      inspect(is_list(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(is_nil(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.concat(Enum.at(l, 0), [1]))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.concat([1], Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.take(Enum.at(l, 0), 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.drop(Enum.at(l, 0), 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.into(Enum.at(l, 0), []))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.uniq(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 0) |> Enum.map(fn x -> x end))
    end)
    :ok
  end

  def list_list_present_3() do
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 0) |> length())
    end)
    show(fn ->
      l = [[1]]
      inspect(List.delete(Enum.at(l, 0), 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.max(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.min(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.find(Enum.at(l, 0), fn x -> x > 0 end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.to_list(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.insert_at(Enum.at(l, 0), 0, 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.delete_at(Enum.at(l, 0), 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.replace_at(Enum.at(l, 0), 0, 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(if Enum.at(l, 0) do length(Enum.at(l, 0)) else 0 end)
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(l, 0) || [])
    end)
    show(fn ->
      l = [[1]]
      inspect(length(Enum.at(l, 0) || []))
    end)
    show(fn ->
      l = [[1]]
      inspect((Enum.at(l, 0) || []) ++ [1])
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.sum(Enum.at(l, 0) || []))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.frequencies(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.group_by(Enum.at(l, 0), fn x -> x end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.chunk_every(Enum.at(l, 0), 2))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.slice(Enum.at(l, 0), 0, 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.split(Enum.at(l, 0), 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.map_join(Enum.at(l, 0), ",", fn x -> x end))
    end)
    :ok
  end

  def list_list_present_4() do
    show(fn ->
      l = [[1]]
      inspect(Enum.min_max(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.dedup(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.to_string(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.product(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.sort_by(Enum.at(l, 0), fn x -> x end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.with_index(Enum.at(l, 0), 1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.reduce(Enum.at(l, 0), fn x, a -> x + a end))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.foldl(Enum.at(l, 0), 0, fn x, a -> x + a end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.fetch(Enum.at(l, 0), 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.fetch!(Enum.at(l, 0), 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.starts_with?(Enum.at(l, 0), [1]))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.scan(Enum.at(l, 0), fn x, a -> x + a end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.take_while(Enum.at(l, 0), fn x -> x > 0 end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.split_with(Enum.at(l, 0), fn x -> x > 0 end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.flat_map(Enum.at(l, 0), fn x -> [x] end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.intersperse(Enum.at(l, 0), 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.zip_with(Enum.at(l, 0), [1], fn a, b -> a + b end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.count(Enum.at(l, 0), fn x -> x > 0 end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.reject(Enum.at(l, 0), fn x -> x > 0 end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.map(Enum.at(l, 0), &(&1 + 1)))
    end)
    :ok
  end

  def list_list_present_5() do
    show(fn ->
      l = [[1]]
      inspect(Enum.sum(Enum.map(Enum.at(l, 0), fn x -> x end)))
    end)
    show(fn ->
      l = [[1]]
      inspect(String.split("a b") ++ Enum.map(Enum.at(l, 0), &Integer.to_string/1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Kernel.length(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.each(Enum.at(l, 0), fn _ -> :ok end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.find_index(Enum.at(l, 0), fn x -> x == 1 end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.max_by(Enum.at(l, 0), fn x -> x end))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.unzip(Enum.map(Enum.at(l, 0), fn x -> {x, x} end)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.map(Enum.at(l, 0), fn x -> x end) |> Enum.sum())
    end)
    show(fn ->
      l = [[1]]
      inspect(List.last(Enum.at(l, 0), 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(List.first(Enum.at(l, 0), 0))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.join(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.take(Enum.at(l, 0), -1))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.reverse(Enum.at(l, 0), [1]))
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.at(Enum.at(l, 0), 0, 9))
    end)
    show(fn ->
      l = [[1]]
      inspect([Enum.at(l, 0)])
    end)
    show(fn ->
      l = [[1]]
      inspect({Enum.at(l, 0), 1})
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.count([Enum.at(l, 0), [1]]))
    end)
    show(fn ->
      l = [[1]]
      inspect(case Enum.at(l, 0) do [a, b] -> a + b
        _ -> 0 end)
    end)
    show(fn ->
      l = [[1]]
      inspect(case Enum.at(l, 0) do x when is_list(x) -> length(x)
        _ -> -1 end)
    end)
    show(fn ->
      l = [[1]]
      inspect(case Enum.at(l, 0) do x when length(x) > 0 -> 1
        _ -> -1 end)
    end)
    :ok
  end

  def list_list_present_6() do
    show(fn ->
      l = [[1]]
      inspect(case Enum.at(l, 0) do x when hd(x) > 0 -> 1
        _ -> -1 end)
    end)
    show(fn ->
      l = [[1]]
      inspect(for x <- Enum.at(l, 0), x > 0, do: x * 2)
    end)
    show(fn ->
      l = [[1]]
      inspect(for x <- [1], y <- Enum.at(l, 0), do: x + y)
    end)
    show(fn ->
      l = [[1]]
      inspect(Enum.map(Enum.at(l, 0), fn x -> x end) == [])
    end)
    :ok
  end

  def tuple_tuple_present_1() do
    show(fn ->
      l = [{1, 2}]
      inspect(elem(Enum.at(l, 0), 0))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(tuple_size(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [{1, 2}]
      {a, b} = Enum.at(l, 0)
      inspect(a + b)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(case Enum.at(l, 0) do {a, _} -> a
        nil -> 0 end)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(case Enum.at(l, 0) do {a, _} -> a
        _ -> 0 end)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(case Enum.at(l, 0) do {a, _} -> a end)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Tuple.to_list(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(put_elem(Enum.at(l, 0), 0, 1))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(inspect(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.at(l, 0) == {1, 2})
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.at(l, 0) == nil)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(is_tuple(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(is_nil(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(if Enum.at(l, 0) do elem(Enum.at(l, 0), 0) else 0 end)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.at(l, 0) || {0, 0})
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(elem(Enum.at(l, 0) || {0, 0}, 0))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect([Enum.at(l, 0)])
    end)
    show(fn ->
      l = [{1, 2}]
      inspect({Enum.at(l, 0), 1})
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Tuple.insert_at(Enum.at(l, 0), 0, 1))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Tuple.delete_at(Enum.at(l, 0), 0))
    end)
    :ok
  end

  def tuple_tuple_present_2() do
    show(fn ->
      l = [{1, 2}]
      inspect(Tuple.product(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Tuple.sum(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(case Enum.at(l, 0) do x when is_tuple(x) -> 1
        _ -> 0 end)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(case Enum.at(l, 0) do x when tuple_size(x) == 2 -> 1
        _ -> 0 end)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(case Enum.at(l, 0) do x when elem(x, 0) == 1 -> 1
        _ -> 0 end)
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.at(l, 0) |> elem(0))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.map([Enum.at(l, 0)], fn x -> x end))
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.at(l, 0) > {1, 2})
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Enum.at(l, 0) < {1, 2})
    end)
    show(fn ->
      l = [{1, 2}]
      inspect(Kernel.elem(Enum.at(l, 0), 1))
    end)
    :ok
  end

  def map_map_present_1() do
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.get(Enum.at(l, 0), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 0)["a"])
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
      inspect(Map.keys(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.values(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(map_size(Enum.at(l, 0)))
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
      inspect(Map.merge(Enum.at(l, 0), %{"z" => 1}))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.merge(%{"z" => 1}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.delete(Enum.at(l, 0), "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.to_list(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.map(Enum.at(l, 0), fn {k, v} -> {k, v} end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.count(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      %{"a" => x} = Enum.at(l, 0)
      inspect(x)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(case Enum.at(l, 0) do %{"a" => x} -> x
        _ -> 0 end)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(case Enum.at(l, 0) do %{"a" => x} -> x
        nil -> -1 end)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(case Enum.at(l, 0) do %{"a" => x} -> x end)
    end)
    :ok
  end

  def map_map_present_2() do
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.update(Enum.at(l, 0), "a", 0, fn x -> x + 1 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.update!(Enum.at(l, 0), "a", fn x -> x + 1 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(is_map(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(is_nil(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(inspect(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 0) == %{})
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 0) == nil)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(if Enum.at(l, 0) do map_size(Enum.at(l, 0)) else 0 end)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 0) || %{})
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.get(Enum.at(l, 0) || %{}, "a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(map_size(Enum.at(l, 0) || %{}))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.new(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.put_new(Enum.at(l, 0), "b", 1))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.take(Enum.at(l, 0), ["a"]))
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
      inspect(Map.split(Enum.at(l, 0), ["a"]))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.filter(Enum.at(l, 0), fn {_, v} -> v > 0 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.equal?(Enum.at(l, 0), %{}))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.into(Enum.at(l, 0), %{}))
    end)
    :ok
  end

  def map_map_present_3() do
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.to_list(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(for {k, v} <- Enum.at(l, 0), do: {k, v})
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.reduce(Enum.at(l, 0), 0, fn {_, v}, a -> a + v end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 0) |> Map.get("a"))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 0) |> Map.keys() |> length())
    end)
    show(fn ->
      l = [%{"a" => 1}]
      f = fn m -> Map.get(m, "a") end
      inspect(f.(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      f = fn %{"a" => x} -> x end
      inspect(f.(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect([Enum.at(l, 0)])
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect({Enum.at(l, 0), 1})
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.map([Enum.at(l, 0)], fn m -> m["a"] end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.map([Enum.at(l, 0)], fn m -> Map.get(m, "a") end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(with %{"a" => x} <- Enum.at(l, 0) do x else _ -> :no end)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(case Enum.at(l, 0) do x when is_map(x) -> 1
        _ -> 0 end)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(case Enum.at(l, 0) do x when map_size(x) > 0 -> 1
        _ -> 0 end)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.get_lazy(Enum.at(l, 0), "a", fn -> 0 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.replace(Enum.at(l, 0), "a", 3))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.reject(Enum.at(l, 0), fn {_, v} -> v > 0 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.from_keys(Map.keys(Enum.at(l, 0)), 0))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.sort(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.empty?(Enum.at(l, 0)))
    end)
    :ok
  end

  def map_map_present_4() do
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.member?(Enum.at(l, 0), {"a", 1}))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.intersect(Enum.at(l, 0), %{"a" => 5}))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.sum(Map.values(Enum.at(l, 0))))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(l, 0)["a"] + 1)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect((Enum.at(l, 0)["a"] || 0) + 1)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.get(Enum.at(l, 0), "a") + 1)
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.find(Enum.at(l, 0), fn {_, v} -> v > 0 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.filter(Enum.at(l, 0), fn {_, v} -> v > 0 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Kernel.map_size(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.max_by(Enum.at(l, 0), fn {_, v} -> v end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.min_by(Enum.at(l, 0), fn {_, v} -> v end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.sort_by(Enum.at(l, 0), fn {_, v} -> v end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.group_by(Enum.at(l, 0), fn {_, v} -> v end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.any?(Enum.at(l, 0), fn {_, v} -> v > 0 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.all?(Enum.at(l, 0), fn {_, v} -> v > 0 end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.map(Enum.at(l, 0), fn {k, _} -> k end) |> Enum.join(","))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.flat_map(Enum.at(l, 0), fn {k, v} -> [k, v] end))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.merge(Enum.at(l, 0), Enum.at(l, 0)))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.zip(Enum.at(l, 0), [1]))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.with_index(Enum.at(l, 0)))
    end)
    :ok
  end

  def map_map_present_5() do
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.at(Enum.at(l, 0), 0))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.take(Enum.at(l, 0), 1))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Enum.join(Map.keys(Enum.at(l, 0)), ","))
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(Map.keys(Enum.at(l, 0)) ++ ["z"])
    end)
    show(fn ->
      l = [%{"a" => 1}]
      inspect(map_size(Enum.at(l, 0)) + 1)
    end)
    :ok
  end

  def main() do
    list_list_at_1()
    list_list_at_2()
    list_list_at_3()
    list_list_at_4()
    list_list_at_5()
    list_list_at_6()
    list_list_idx()
    tuple_tuple_at_1()
    tuple_tuple_at_2()
    tuple_tuple_idx()
    map_map_at_1()
    map_map_at_2()
    map_map_at_3()
    map_map_at_4()
    map_map_at_5()
    map_map_idx()
    kwl_keyword_idx_1()
    kwl_keyword_idx_2()
    list_list_present_1()
    list_list_present_2()
    list_list_present_3()
    list_list_present_4()
    list_list_present_5()
    list_list_present_6()
    tuple_tuple_present_1()
    tuple_tuple_present_2()
    map_map_present_1()
    map_map_present_2()
    map_map_present_3()
    map_map_present_4()
    map_map_present_5()
  end
end

Main.main()
