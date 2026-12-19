defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def part1() do
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      inspect(Map.fetch(m, "zz") == Enum.at(l, 5))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      inspect(Enum.at(l, 5) == Map.fetch(m, "zz"))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      inspect(Map.fetch(m, "a") == Enum.at(l, 0))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      inspect(Enum.at(l, 0) == Map.fetch(m, "a"))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      inspect(Map.fetch(m, "zz") != Enum.at(l, 5))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      inspect(Enum.at(l, 5) != Map.fetch(m, "zz"))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      inspect(Map.fetch(m, "zz") === Enum.at(l, 5))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      inspect(Map.fetch(m, "zz") !== Enum.at(l, 5))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      inspect(Enum.at(l, 5) === Map.fetch(m, "zz"))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.fetch(m, "zz") == Map.get(m, "q"))
    end)
    :ok
  end

  def part2() do
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "q") == Map.fetch(m, "zz"))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.fetch(m, "a") == Map.get(m, "a"))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      inspect(Map.fetch(m, "zz") == Enum.find(l, fn x -> x > 3 end))
    end)
    show(fn ->
      l = [nil, :a]
      inspect(Enum.at(l, 0) == Enum.at(l, 7))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(x == y)
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(y == x)
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(x != y)
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(x in [y])
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(y in [x])
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(Enum.find_index([x], fn v -> v == y end))
    end)
    :ok
  end

  def part3() do
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(Enum.count([x], &(&1 == y)))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(if x == y, do: :same, else: :other)
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(x == y or false)
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(not (x == y))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(cond do x == y -> :same; true -> :other end)
    end)
    show(fn ->
      m = %{"a" => "s"}
      l = ["s"]
      inspect(Map.fetch(m, "zz") == Enum.at(l, 5))
    end)
    show(fn ->
      m = %{"a" => 1.5}
      l = [1.5]
      inspect(Map.fetch(m, "zz") == Enum.at(l, 5))
    end)
    show(fn ->
      m = %{"a" => true}
      l = [true]
      inspect(Map.fetch(m, "zz") == Enum.at(l, 5))
    end)
    show(fn ->
      m = %{"a" => [1]}
      l = [[1]]
      inspect(Map.fetch(m, "zz") == Enum.at(l, 5))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Keyword.fetch([a: 1], :b) == Map.get(m, "zz"))
    end)
    :ok
  end

  def part4() do
    show(fn ->
      x = 1.5
      l = [1, 2]
      inspect(x not in l)
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(Enum.count([y], &(&1 == x)))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(Enum.find_index([y], fn v -> v == x end))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(Enum.find_index([y], &(&1 == x)))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(Enum.map([y], fn v -> v == x end))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(Enum.any?([y], &(&1 == x)))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(Enum.filter([y], &(&1 != x)))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(Enum.reject([x], &(&1 == y)))
    end)
    show(fn ->
      m = %{"a" => 1}
      l = [1]
      x = Map.fetch(m, "zz")
      y = Enum.at(l, 5)
      inspect(Enum.find([x], &(&1 == y)))
    end)
    show(fn ->
      l = [nil, :a]
      inspect(Enum.at(l, 0) != Enum.at(l, 7))
    end)
    :ok
  end

  def part5() do
    show(fn ->
      l = [nil, :a]
      x = Enum.at(l, 0)
      y = Enum.at(l, 7)
      inspect(x == y)
    end)
    show(fn ->
      l = [nil, :a]
      inspect(Enum.find(l, &is_nil/1) == Enum.at(l, 9))
    end)
    show(fn ->
      m = %{a: nil}
      inspect(Map.get(m, :a) == Map.get(m, :b))
    end)
    show(fn ->
      y = Enum.at([:a], 4)
      z = :nil
      inspect(y == z)
    end)
    show(fn ->
      y = Enum.at([:a], 4)
      z = nil
      inspect(y == z)
    end)
    show(fn ->
      x = Enum.at([5], 0)
      y = true
      inspect(x in [1, 5] and y)
    end)
    show(fn ->
      x = Enum.at([5], 0)
      y = true
      inspect(x in [1, 5] or y)
    end)
    show(fn ->
      x = Enum.at([5], 0)
      y = true
      inspect(x not in [1, 5] or y and true)
    end)
    show(fn ->
      x = Enum.at([5], 0)
      y = true
      inspect(x in [1, 5] && y)
    end)
    show(fn ->
      x = Enum.at([5], 0)
      y = true
      inspect(x in [1, 5] || y)
    end)
    :ok
  end

  def part6() do
    show(fn ->
      x = Enum.at([5], 0)
      y = true
      inspect(if x in [1, 5] and y, do: 1, else: 2)
    end)
    show(fn ->
      x = 1.5
      l = [1, 2]
      z = true
      inspect(x in l or z)
    end)
    show(fn ->
      x = 1.5
      l = [1, 2]
      z = true
      inspect(x not in l and z)
    end)
    show(fn ->
      x = Enum.at([5], 0)
      inspect(x not in [1, 2])
    end)
    show(fn ->
      x = Enum.at([5], 3)
      inspect(x not in [1, 2])
    end)
    :ok
  end

  def main() do
    part1()
    part2()
    part3()
    part4()
    part5()
    part6()
  end
end

Main.main()
