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
      l = [:a, nil]
      inspect(nil in l)
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.at([:a], 4) in l)
    end)
    show(fn ->
      l = [:a, :b]
      inspect(Enum.at([:a], 4) in l)
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.at(l, 1) in l)
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.at(l, 9) in [nil])
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.member?(l, Enum.at([:a], 4)))
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.member?(l, nil))
    end)
    show(fn ->
      l = [:a, nil, nil]
      inspect(Enum.uniq(l))
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.uniq([Enum.at(l, 1), Enum.at(l, 5)]))
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.uniq([Enum.at(l, 0), Enum.at(l, 1), Enum.at(l, 5), nil]))
    end)
    :ok
  end

  def part2() do
    show(fn ->
      l = [:a, nil]
      z = Enum.at(l, 5)
      inspect(case Enum.at(l, 1) do ^z -> :same; _ -> :other end)
    end)
    show(fn ->
      l = [:a, nil]
      inspect({Enum.at(l, 1)} == {Enum.at(l, 5)})
    end)
    show(fn ->
      l = [:a, nil]
      inspect([Enum.at(l, 1)] == [Enum.at(l, 5)])
    end)
    show(fn ->
      l = [:a, nil]
      inspect({Enum.at(l, 1), 1} == {nil, 1})
    end)
    show(fn ->
      l = [:a, nil]
      inspect([Enum.at(l, 1)] == [nil])
    end)
    show(fn ->
      z = nil
      inspect(z == Enum.at([:a], 4))
    end)
    show(fn ->
      z = nil
      inspect(Enum.at([:a], 4) == z)
    end)
    show(fn ->
      z = nil
      inspect(z != Enum.at([:a], 4))
    end)
    show(fn ->
      z = nil
      inspect(z === Enum.at([:a], 4))
    end)
    show(fn ->
      z = :a
      inspect(z == Enum.at([:a], 4))
    end)
    :ok
  end

  def part3() do
    show(fn ->
      z = :a
      inspect(z == Enum.at([:a], 0))
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.at(l, 1) == Enum.at(l, 5))
    end)
    show(fn ->
      inspect(Enum.zip([Map.fetch(%{a: 1}, :a)], [Enum.at([1], 0)]))
    end)
    show(fn ->
      inspect({Map.fetch(%{a: 1}, :b), Enum.at([1], 5)})
    end)
    show(fn ->
      inspect([{:error, Enum.at([1], 5)}])
    end)
    show(fn ->
      inspect([{:error, nil}])
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.count(l, fn x -> x == nil end))
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.filter(l, fn x -> x == Enum.at(l, 7) end))
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.find_index(l, fn x -> x == nil end))
    end)
    show(fn ->
      l = [:a, nil]
      inspect(List.delete(l, Enum.at(l, 7)))
    end)
    :ok
  end

  def part4() do
    show(fn ->
      l = [:a, nil]
      inspect(Enum.at(l, 7) not in l)
    end)
    show(fn ->
      l = [:a, nil]
      inspect(l -- [Enum.at(l, 7)])
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.dedup([Enum.at(l, 1), Enum.at(l, 7)]))
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.any?(l, fn x -> x == Enum.at(l, 7) end))
    end)
    show(fn ->
      l = [:a, nil]
      inspect([{Enum.at(l, 1), 1}] == [{Enum.at(l, 7), 1}])
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.at(l, 1) == nil)
    end)
    show(fn ->
      l = [:a, nil]
      inspect(is_nil(Enum.at(l, 1)))
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.at(l, 7) in [:a, nil])
    end)
    show(fn ->
      l = [:a, nil]
      inspect(Enum.member?([:a, nil], Enum.at(l, 7)))
    end)
    :ok
  end

  def main() do
    part1()
    part2()
    part3()
    part4()
  end
end

Main.main()
