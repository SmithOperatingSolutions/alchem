defmodule PinsLists do
  defp check(true), do: :ok
  defp check(false), do: raise("assertion failed")

  def classify(expected, pair) do
    case pair do
      {^expected, label} -> label
      {_, _} -> "other"
    end
  end

  def double(n), do: n * 2

  def main() do
    check(classify(1, {1, "match"}) == "match")
    check(classify(1, {2, "miss"}) == "other")
    first = 3
    [^first | rest] = [3, 1, 2]
    check(rest == [1, 2])
    name = "a"
    %{"k" => ^name} = %{"k" => "a"}
    numbers = Enum.to_list(1..5//1)
    check(numbers == [1, 2, 3, 4, 5])
    check(Enum.to_list(3..2//1) == [])
    check(Enum.to_list(-1..1//1) == [-1, 0, 1])
    check(Enum.reverse(numbers) == [5, 4, 3, 2, 1])
    check(numbers == [1, 2, 3, 4, 5])
    check(Enum.take(numbers, 2) == [1, 2])
    check(Enum.take(numbers, 9) == numbers)
    check(Enum.drop(numbers, 2) == [3, 4, 5])
    check(Enum.drop(numbers, 9) == [])
    check(Enum.member?(numbers, 4))
    check(not Enum.member?(numbers, 6))
    check(Enum.member?([[1], [2]], [2]))
    check(Enum.sort([3, 1, 2]) == [1, 2, 3])
    check(Enum.sort(["b", "a", "c"]) == ["a", "b", "c"])
    empty = Enum.sort([])
    check(empty == [])
    pairs = Enum.zip(["x", "y", "z"], numbers)
    check(pairs == [{"x", 1}, {"y", 2}, {"z", 3}])
    merged = Map.merge(%{"a" => 1, "b" => 2}, %{"b" => 20, "c" => 30})
    check(Map.to_list(merged) == [{"a", 1}, {"b", 20}, {"c", 30}])
    total = numbers |> Enum.reverse() |> Enum.take(3) |> Enum.map(&double/1) |> Enum.reduce(0, fn n, acc -> acc + n end)
    check(total == 24)
    IO.puts("pins and lists ready")
  end
end

PinsLists.main()
