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
      x = 5
      inspect(x in 1..9000000000000//3)
    end)
    show(fn ->
      x = 5
      r = 1..9000000000000//3
      inspect(x in r)
    end)
    show(fn ->
      x = 5
      r = 9000000000000..1//-7
      inspect(x in r)
    end)
    show(fn ->
      x = 5
      r = 9000000000000..1
      inspect(x in r)
    end)
    show(fn ->
      x = 5
      inspect(x in 9000000000000..1)
    end)
    show(fn ->
      x = 5
      inspect(x in 9000000000000..1//-1)
    end)
    show(fn ->
      x = 5
      inspect(x not in 1..9000000000000//3)
    end)
    show(fn ->
      x = 6
      inspect(case x do n when n in 1..9000000000000//2 -> :in; _ -> :out end)
    end)
    show(fn ->
      x = 5
      inspect(Enum.filter([1, 2, 3], &(&1 in 1..9000000000000//2)))
    end)
    show(fn ->
      x = 5
      inspect(Enum.filter([1, 2, 3], fn n -> n in 1..9000000000000//2 end))
    end)
    :ok
  end

  def part2() do
    show(fn ->
      x = 5
      inspect(for n <- [1, 2, 3], n in 1..9000000000000//2, do: n)
    end)
    show(fn ->
      x = 5
      inspect(x in -9000000000000..9000000000000//5)
    end)
    show(fn ->
      x = 5
      inspect(x in 9000000000000..-9000000000000//-5)
    end)
    show(fn ->
      x = 0
      inspect(x in 9000000000000..-9000000000000//-5)
    end)
    show(fn ->
      x = 5
      inspect(x in -9223372036854775808..9223372036854775807//2)
    end)
    show(fn ->
      x = 0
      inspect(x in -9223372036854775808..9223372036854775807//2)
    end)
    show(fn ->
      x = 5
      inspect(x in 9223372036854775807..-9223372036854775808//-3)
    end)
    show(fn ->
      x = 4
      inspect(x in 9223372036854775807..-9223372036854775808//-3)
    end)
    show(fn ->
      x = Enum.at([5], 3)
      inspect(x not in 1..9000000000000//2)
    end)
    show(fn ->
      x = 5
      inspect(Enum.fetch!(-9223372036854775808..9223372036854775807, -1))
    end)
    :ok
  end

  def part3() do
    show(fn ->
      x = 5
      inspect(Enum.fetch!(-9223372036854775808..9223372036854775807, 0))
    end)
    show(fn ->
      inspect(Enum.fetch!(-9223372036854775808..9223372036854775807, 9223372036854775807))
    end)
    show(fn ->
      inspect(Enum.fetch!(-9223372036854775808..9223372036854775807, -9223372036854775808))
    end)
    show(fn ->
      inspect(Enum.fetch!(9223372036854775807..-9223372036854775808//-1, -1))
    end)
    show(fn ->
      inspect(Enum.fetch!(9223372036854775807..-9223372036854775808//-1, 0))
    end)
    show(fn ->
      inspect(Enum.fetch!(-9223372036854775808..9223372036854775807//3, -1))
    end)
    show(fn ->
      inspect(Enum.fetch!(0..9223372036854775807, -1))
    end)
    show(fn ->
      inspect(Enum.fetch!(-9223372036854775808..0, -1))
    end)
    show(fn ->
      inspect(Enum.fetch!(-9223372036854775808..0, 0))
    end)
    show(fn ->
      inspect(Enum.fetch!(-9223372036854775808..-1, -1))
    end)
    :ok
  end

  def part4() do
    show(fn ->
      inspect(Enum.fetch!(-5..9223372036854775807, -1))
    end)
    show(fn ->
      inspect(Enum.fetch!(-5..9223372036854775807, 9223372036854775807))
    end)
    show(fn ->
      x = 5
      r = 1..9
      y = true
      inspect(x in r and y)
    end)
    show(fn ->
      x = 5
      r = 9..1//-1
      y = true
      inspect(x in r and x in r and y)
    end)
    show(fn ->
      x = 5
      r = 1..9
      inspect(x in r or x in 20..10//-1)
    end)
    show(fn ->
      x = 5
      r = 1..9
      inspect(Enum.map([1, 20], &(&1 not in r)))
    end)
    show(fn ->
      x = 5
      r = 1..9
      inspect(x not in r)
    end)
    show(fn ->
      inspect(-9223372036854775808)
    end)
    show(fn ->
      x = -9223372036854775808
      inspect(x + 1)
    end)
    show(fn ->
      inspect(%{-9223372036854775808 => 1})
    end)
    :ok
  end

  def part5() do
    show(fn ->
      inspect(Enum.take(-9223372036854775808..-9223372036854775806, 2))
    end)
    show(fn ->
      x = -9223372036854775808
      inspect(case x do -9223372036854775808 -> :least; _ -> :other end)
    end)
    show(fn ->
      inspect([-9223372036854775808, -0x8000000000000000, -9_223_372_036_854_775_808] |> Enum.uniq())
    end)
    :ok
  end

  def main() do
    part1()
    part2()
    part3()
    part4()
    part5()
  end
end

Main.main()
