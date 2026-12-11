defmodule NumberEquality do
  # == and != compare numbers by value within lists, tuples and maps;
  # === and !== compare a number's kind too, and a map's keys are compared
  # as they are.
  def readings(), do: [{"a", 10}, {"b", 5.5}]
  def wanted(), do: [{"a", 10.0}, {"b", 5.5}]

  def changed(before, now), do: Enum.filter(Enum.zip(before, now), fn {a, b} -> a != b end)

  def main do
    whole = [1, 2, 3]
    real = [1.0, 2.0, 3.0]
    IO.inspect({whole == real, whole != real, whole === real, whole !== real})
    mixed = [1, 2.0, 3]
    IO.inspect({mixed == whole, mixed == real, mixed === [1, 2.0, 3], mixed === whole})
    IO.inspect({{1, "x"} == {1.0, "x"}, {1, "x"} == {1.0, "y"}, {:ok, 2} == {:ok, 2.0}})
    IO.inspect({%{"k" => 1} == %{"k" => 1.0}, %{"k" => 1} == %{"k" => 1.5}, %{1 => :a} == %{1.0 => :a}})
    IO.inspect(readings() == wanted())
    IO.inspect(changed(whole, [1.0, 2.5, 3.0]))
    IO.inspect(Enum.find_index([[1, 2], [3]], fn pair -> pair == [3.0] end))
    IO.inspect({List.first(mixed) == 1.0, List.last(mixed) == 3.0, Enum.at(mixed, 1) == 2})
    IO.inspect({[0.0] == [-0.0], [0.0] === [-0.0], MapSet.new([1]) == MapSet.new([1.0])})
    IO.inspect(if whole == real, do: "the same numbers", else: "others")
  end
end

NumberEquality.main()
