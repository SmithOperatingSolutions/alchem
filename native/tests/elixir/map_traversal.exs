defmodule Traversal do
  defp check(true), do: :ok
  defp check(false), do: raise("assertion failed")

  def observed() do
    IO.puts("map-once")
    %{2 => "two", 1 => "one"}
  end

  def key() do
    IO.puts("key-once")
    1
  end

  def main() do
    data = %{3 => "three", -1 => "negative", 2 => "two"}
    check(Map.keys(data) == [-1, 2, 3])
    check(Map.values(data) == ["negative", "two", "three"])
    snapshot = Map.to_list(data)
    check(snapshot == [{-1, "negative"}, {2, "two"}, {3, "three"}])
    check(Map.keys(data) == Map.keys(%{2 => "two", 3 => "three", -1 => "negative"}))
    positive = data |> Map.to_list() |> Enum.filter(fn entry -> elem(entry, 0) > 0 end) |> Enum.map(fn entry -> elem(entry, 1) end)
    check(positive == ["two", "three"])
    removed = data |> Map.delete(2)
    check(Map.keys(removed) == [-1, 3] and map_size(data) == 3)
    check(data[2] == "two" and not Map.has_key?(removed, 2))
    check(Map.delete(data, 99) == data)
    check(Map.to_list(Map.put(data, 4, "four")) != snapshot)
    check(snapshot == [{-1, "negative"}, {2, "two"}, {3, "three"}])
    empty = %{}
    check(Map.keys(empty) == [] and Map.values(empty) == [] and Map.to_list(empty) == [])
    check(Map.delete(empty, "absent") == empty)
    single = %{"a" => true}
    check(Map.delete(single, "a") == empty and single["a"])
    words = %{"β" => 4, "é" => 3, "aa" => 2, "a" => 1}
    check(Map.keys(words) == ["a", "aa", "é", "β"])
    check(Map.values(words) == [1, 2, 3, 4])
    truth = %{true => "yes", false => "no"}
    check(Map.keys(truth) == [false, true])
    check(Map.to_list(truth) == [{false, "no"}, {true, "yes"}])
    extremes = %{9223372036854775807 => 1, -9223372036854775808 => 2, 0 => 3}
    check(Map.keys(extremes) == [-9223372036854775808, 0, 9223372036854775807])
    callbacks = %{true => fn -> 2 end, false => fn -> 1 end}
    check(Map.keys(callbacks) == [false, true])
    check(Enum.at(Map.values(callbacks), 0).() == 1 and elem(Enum.at(Map.to_list(callbacks), 1), 1).() == 2)
    check(Map.delete(callbacks, false)[true].() == 2 and callbacks[false].() == 1)
    check(Map.keys(observed()) == [1, 2])
    check(Map.values(observed()) == ["one", "two"])
    check(Map.to_list(observed()) == [{1, "one"}, {2, "two"}])
    check(Map.delete(observed(), key()) == %{2 => "two"})
    IO.puts("traversal ready")
  end
end

Traversal.main()
