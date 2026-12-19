defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def ranges() do
    show(fn ->
      inspect(Enum.at(-9223372036854775808..9223372036854775807, -1))
    end)
    show(fn ->
      inspect(Enum.at(-9223372036854775808..9223372036854775807, 5))
    end)
    show(fn ->
      inspect(Enum.min_max(-9223372036854775808..9223372036854775807//3))
    end)
    show(fn ->
      inspect(Range.new(-9223372036854775808, 9223372036854775807) |> Enum.take(-2))
    end)
    show(fn ->
      inspect(Enum.member?(-9223372036854775808..9223372036854775807, 5))
    end)
    show(fn ->
      inspect(Enum.min(-9223372036854775808..9223372036854775807))
    end)
    show(fn ->
      inspect(Enum.count(1..100000000000))
    end)
    show(fn ->
      inspect(Enum.min(1..100000000000//7))
    end)
    show(fn ->
      inspect(Enum.at(1..100000000000, 99999999))
    end)
    show(fn ->
      inspect(Enum.slice(-9223372036854775808..9223372036854775807, 1, 2))
    end)
    show(fn ->
      inspect(Enum.take(-9223372036854775808..9223372036854775807, 2))
    end)
    show(fn ->
      inspect(Enum.each(9223372036854775806..9223372036854775807, fn x -> IO.inspect(x) end))
    end)
  end

  def ranges_2() do
    show(fn ->
      inspect(Enum.fetch(-9223372036854775808..9223372036854775807, -1))
    end)
    show(fn ->
      inspect(Enum.empty?(-9223372036854775808..9223372036854775807))
    end)
    show(fn ->
      inspect(Enum.product(1..3))
    end)
    show(fn ->
      inspect(Time.to_seconds_after_midnight(%Time{hour: 0, minute: 0, second: 0, microsecond: {1000000, 6}}))
    end)
    show(fn ->
      inspect(Time.to_seconds_after_midnight(%Time{hour: 25, minute: 0, second: 0, microsecond: {0, 0}}))
    end)
    show(fn ->
      inspect(Time.to_seconds_after_midnight(%Time{hour: 0, minute: 61, second: 0, microsecond: {0, 0}}))
    end)
    show(fn ->
      inspect(Time.to_string(%Time{hour: 25, minute: 0, second: 0, microsecond: {0, 0}}))
    end)
    show(fn ->
      inspect(Time.add(%Time{hour: 0, minute: 0, second: 0, microsecond: {1000000, 6}}, 1))
    end)
    show(fn ->
      inspect(Time.to_erl(%Time{hour: 25, minute: 0, second: 0, microsecond: {0, 0}}))
    end)
    show(fn ->
      inspect(Time.truncate(%Time{hour: 0, minute: 0, second: 0, microsecond: {1000000, 6}}, :second))
    end)
    show(fn ->
      inspect(Time.compare(%Time{hour: 0, minute: 0, second: 0, microsecond: {1000000, 6}}, ~T[00:00:01]))
    end)
    show(fn ->
      inspect(Time.to_seconds_after_midnight(%Time{hour: 0, minute: 0, second: 61, microsecond: {5, 6}}))
    end)
  end

  def ranges_3() do
    show(fn ->
      inspect(Enum.count(1..10//3))
    end)
    show(fn ->
      inspect(Enum.count(1..0//1))
    end)
    show(fn ->
      inspect(Enum.at(1..10//3, 3))
    end)
    show(fn ->
      inspect(Enum.at(1..10//3, 4))
    end)
    show(fn ->
      inspect(Enum.at(10..1//-3, 1, 99))
    end)
    show(fn ->
      inspect(Enum.at(1..0//1, 0, 99))
    end)
    show(fn ->
      inspect(Enum.fetch(1..3, 5))
    end)
    show(fn ->
      inspect(Enum.fetch!(1..3, 5))
    end)
    show(fn ->
      inspect(Enum.fetch!(1..3, -1))
    end)
    show(fn ->
      inspect(Enum.min(1..0//1))
    end)
    show(fn ->
      inspect(Enum.min(10..1//-4))
    end)
    show(fn ->
      inspect(Enum.max(1..10//4))
    end)
  end

  def ranges_4() do
    show(fn ->
      inspect(Enum.min_max(1..10//4))
    end)
    show(fn ->
      inspect(Enum.sum(1..10//3))
    end)
    show(fn ->
      inspect(Enum.take(1..10, 3))
    end)
    show(fn ->
      inspect(Enum.take(1..10, -3))
    end)
    show(fn ->
      inspect(Enum.take(10..1//-3, -2))
    end)
    show(fn ->
      inspect(Enum.take(1..0//1, 2))
    end)
    show(fn ->
      inspect(Enum.slice(1..10, 2, 3))
    end)
    show(fn ->
      inspect(Enum.slice(1..10, -3, 2))
    end)
    show(fn ->
      inspect(Enum.slice(1..10, -30, 2))
    end)
    show(fn ->
      inspect(Enum.slice(1..10, 8, 20))
    end)
    show(fn ->
      inspect(Enum.slice(1..10//3, 1, 2))
    end)
    show(fn ->
      inspect(Enum.slice(1..10, 2, -1))
    end)
  end

  def ranges_5() do
    show(fn ->
      inspect(Range.to_list(1..10//4))
    end)
    show(fn ->
      inspect(Range.to_list(5..1//-2))
    end)
    show(fn ->
      inspect(Enum.to_list(9223372036854775807..-9223372036854775808//-9223372036854775808))
    end)
    show(fn ->
      inspect(Enum.at(9223372036854775807..-9223372036854775808//-9223372036854775808, -1))
    end)
    show(fn ->
      inspect(Enum.to_list(-9223372036854775808..9223372036854775807//9223372036854775807))
    end)
    show(fn ->
      inspect(Enum.reduce(1..5, 0, fn x, a -> x + a end))
    end)
    show(fn ->
      inspect(Enum.reverse(1..5))
    end)
    show(fn ->
      inspect(Time.compare(~T[10:00:00.5], ~T[10:00:00.25]))
    end)
    show(fn ->
      inspect(Time.compare(~T[10:00:00], ~T[10:00:00.000]))
    end)
    show(fn ->
      inspect(Time.to_seconds_after_midnight(~T[23:59:59.999999]))
    end)
  end

  def main() do
    ranges()
    ranges_2()
    ranges_3()
    ranges_4()
    ranges_5()
  end
end

Main.main()
