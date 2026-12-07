defmodule MapSharing do
  import ExUnit.Assertions

  def record(n, counts) do
    Map.put(counts, n, n * 2)
  end

  def drop_even(n, counts) do
    if rem(n, 2) == 0 do
      Map.delete(counts, n)
    else
      counts
    end
  end

  def worker() do
    receive do
      {reply, base, name} ->
        send(reply, Map.put(base, name, 1))
    end
    0
  end

  def main() do
    base = %{"a" => 1, "b" => 2}
    left = Map.put(base, "c", 3)
    right = Map.put(base, "c", 30)
    changed = Map.put(base, "a", 10)
    removed = Map.delete(base, "a")
    assert(base == %{"a" => 1, "b" => 2})
    assert(map_size(base) == 2)
    assert(left["c"] == 3 and right["c"] == 30)
    assert(changed["a"] == 10 and base["a"] == 1)
    assert(not Map.has_key?(removed, "a") and Map.has_key?(base, "a"))
    assert(Map.delete(base, "missing") == base)
    assert(left != right)
    assert(Map.put(removed, "a", 1) == base)

    numbers = Enum.to_list(1..5000)
    big = numbers |> Enum.reduce(%{}, &record/2)
    assert(map_size(big) == 5000)
    assert(big[1] == 2 and big[5000] == 10000)
    assert(Map.get(big, 5001, -1) == -1)
    odd = numbers |> Enum.reduce(big, &drop_even/2)
    assert(map_size(odd) == 2500)
    assert(Map.has_key?(odd, 4999) and not Map.has_key?(odd, 5000))
    assert(map_size(big) == 5000 and Map.has_key?(big, 5000))
    assert(Enum.min(Map.keys(odd)) == 1 and Enum.max(Map.keys(odd)) == 4999)
    assert(Map.values(%{3 => "c", 1 => "a", 2 => "b"}) == ["a", "b", "c"])
    assert(Map.to_list(%{true => 1, false => 0}) == [{false, 0}, {true, 1}])

    merged = Map.merge(%{"a" => 1, "b" => 2}, %{"b" => 20, "c" => 30})
    assert(merged == %{"c" => 30, "b" => 20, "a" => 1})
    key = "k"
    assert(%{key => 1, "k" => 2} == %{"k" => 2})
    nested = %{"xs" => [1, 2], "ys" => []}
    assert(nested == %{"ys" => [], "xs" => [1, 2]})
    assert(nested != %{"ys" => [], "xs" => [2, 1]})
    assert(Map.put(nested, "ys", [3])["ys"] == [3] and nested["ys"] == [])
    assert(Enum.member?([%{"a" => 1}], %{"a" => 1}))
    empty = %{}
    assert(map_size(empty) == 0 and empty == Map.delete(%{"a" => 1}, "a"))
    case merged do
      %{"a" => 1, "b" => second} ->
        assert(second == 20)
      _ ->
        assert(false)
    end
    %{"c" => third} = merged
    assert(third == 30)

    me = self()
    first = spawn(fn -> worker() end)
    second_worker = spawn(fn -> worker() end)
    send(first, {me, merged, "first"})
    send(second_worker, {me, merged, "second"})
    a = receive do
      m -> m
    end
    b = receive do
      m -> m
    end
    assert(map_size(a) == 4 and map_size(b) == 4 and a != b)
    assert(map_size(merged) == 3)
    IO.puts("maps shared safely")
  end
end

MapSharing.main()
