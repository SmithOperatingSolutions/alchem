defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def chunks() do
    show(fn -> inspect(Enum.chunk_every([1, 2, 3], 0), pretty: true) end)

    show(fn -> inspect(Enum.chunk_every([1, 2, 3], 2, 0), pretty: true) end)

    show(fn -> inspect(Enum.chunk_every([1, 2, 3], -1, 1, :discard), pretty: true) end)

    show(fn -> inspect(Enum.chunk_every([1, 2, 3], 0, 2, [0]), pretty: true) end)

    show(fn -> inspect(Enum.chunk_every(1..5, 0), pretty: true) end)

    show(fn -> inspect(Enum.chunk_every(1..5, 2, 0), pretty: true) end)

    show(fn -> inspect(Enum.chunk_every(1..5, 0, 2, [0]), pretty: true) end)

    show(fn -> inspect(Enum.chunk_every(1..5, 2, 2, [0]), pretty: true) end)

    show(fn -> inspect(Enum.chunk_every(Stream.map([1], fn x -> x end), 2, 0), pretty: true) end)

    show(fn ->
      inspect(Enum.chunk_every(Stream.map([1, 2, 3], fn x -> x end), 2), pretty: true)
    end)

    show(fn -> inspect(Enum.chunk_every(MapSet.new([1]), 0), pretty: true) end)

    show(fn -> inspect(Enum.chunk_every(%{a: 1}, 0), pretty: true) end)

    show(fn -> inspect(Enum.chunk_every([], 0), pretty: true) end)

    show(fn -> inspect(Enum.chunk_every(1..0//1, 0), pretty: true) end)

    show(fn -> inspect(Enum.chunk_every(%{}, 0), pretty: true) end)

    :ok
  end

  def steps() do
    show(fn -> inspect(Enum.map_every([1, 2], -1, fn x -> x end), pretty: true) end)

    show(fn -> inspect(Enum.take_every([1, 2], -1), pretty: true) end)

    show(fn -> inspect(Enum.drop_every([1, 2], -1), pretty: true) end)

    show(fn -> inspect(Enum.take_random([1, 2], -1), pretty: true) end)

    show(fn -> inspect(Enum.take_random(1..3, -1), pretty: true) end)

    show(fn -> inspect(Enum.take_random(%{a: 1}, -1), pretty: true) end)

    show(fn -> inspect(Enum.take_random([1, 2], 0), pretty: true) end)

    show(fn -> inspect(Enum.map_every([], -1, fn x -> x end), pretty: true) end)

    show(fn -> inspect(Enum.take_every([], -1), pretty: true) end)

    show(fn -> inspect(Enum.drop_every([], -1), pretty: true) end)

    show(fn -> inspect(Enum.drop_every(%{}, -1), pretty: true) end)

    show(fn -> inspect(Enum.drop_every(%{a: 1}, -1), pretty: true) end)

    show(fn -> inspect(Enum.drop_every(1..0//1, -1), pretty: true) end)

    show(fn -> inspect(Enum.drop_every(1..3, -1), pretty: true) end)

    show(fn -> inspect(Enum.take_every(1..3, -1), pretty: true) end)

    show(fn -> inspect(Enum.map_every(1..3, -1, fn x -> x end), pretty: true) end)

    show(fn -> inspect(Enum.drop_every(Stream.map([1], fn x -> x end), -1), pretty: true) end)

    show(fn -> inspect(Enum.take_every(MapSet.new([1]), -1), pretty: true) end)

    show(fn -> inspect(Enum.drop_every(1..5, 2), pretty: true) end)

    show(fn -> inspect(Enum.take_every(1..5, 2), pretty: true) end)

    show(fn -> inspect(Enum.map_every(1..5, 2, fn x -> x * 10 end), pretty: true) end)

    show(fn -> inspect(Enum.take_random([], -1), pretty: true) end)

    show(fn -> inspect(Enum.take_random(Stream.map([1], fn x -> x end), -1), pretty: true) end)

    :ok
  end

  def slices() do
    show(fn -> inspect(Enum.reverse_slice([1, 2, 3], -1, 2), pretty: true) end)

    show(fn -> inspect(Enum.reverse_slice([1, 2, 3], 1, -2), pretty: true) end)

    show(fn -> inspect(Enum.slice([1, 2, 3], 1, -1), pretty: true) end)

    show(fn -> inspect(Enum.slice(%{a: 1}, 0, -1), pretty: true) end)

    show(fn -> inspect(Enum.slice(1..5, 0, -1), pretty: true) end)

    show(fn -> inspect(Enum.slice(Stream.map([1], fn x -> x end), 0, -1), pretty: true) end)

    show(fn -> inspect(Enum.slice(MapSet.new([1]), 0, -1), pretty: true) end)

    show(fn -> inspect(Enum.slice([1, 2, 3], 2..0//-2), pretty: true) end)

    show(fn -> inspect(Enum.slide([1, 2, 3, 4], -6, 1), pretty: true) end)

    show(fn -> inspect(Enum.slide([1, 2, 3, 4], 1, 3), pretty: true) end)

    show(fn -> inspect(Enum.reverse_slice([], -1, 2), pretty: true) end)

    show(fn -> inspect(Enum.reverse_slice(1..3, -1, 2), pretty: true) end)

    show(fn -> inspect(Enum.slice([], 1, -1), pretty: true) end)

    show(fn -> inspect(Enum.slice(1..3, 2..0//-2), pretty: true) end)

    :ok
  end

  def empties() do
    show(fn -> inspect(Enum.reduce([], fn x, acc -> x + acc end), pretty: true) end)

    show(fn -> inspect(Enum.reduce(1..0//1, fn x, acc -> x + acc end), pretty: true) end)

    show(fn -> inspect(Enum.max([]), pretty: true) end)

    show(fn -> inspect(Enum.min([]), pretty: true) end)

    show(fn -> inspect(Enum.max(1..0//1), pretty: true) end)

    show(fn -> inspect(Enum.min_max([]), pretty: true) end)

    show(fn -> inspect(Enum.max_by([], fn x -> x end), pretty: true) end)

    show(fn -> inspect(Enum.min_by([], fn x -> x end), pretty: true) end)

    show(fn -> inspect(Enum.min_max_by([], fn x -> x end), pretty: true) end)

    show(fn -> inspect(Enum.max([], fn a, b -> a >= b end), pretty: true) end)

    show(fn -> inspect(Enum.min([], fn a, b -> a <= b end), pretty: true) end)

    show(fn -> inspect(Enum.max(1..0//1, fn a, b -> a >= b end), pretty: true) end)

    show(fn -> inspect(Enum.min(1..0//1, fn a, b -> a <= b end), pretty: true) end)

    show(fn -> inspect(Enum.random([]), pretty: true) end)

    show(fn -> inspect(Enum.random(1..0//1), pretty: true) end)

    :ok
  end

  def bounds() do
    show(fn -> inspect(Enum.fetch!([], 0), pretty: true) end)

    show(fn -> inspect(Enum.fetch!([1, 2], 5), pretty: true) end)

    show(fn -> inspect(Enum.fetch!([1, 2], -5), pretty: true) end)

    show(fn -> inspect(Enum.fetch!(1..3, 7), pretty: true) end)

    show(fn -> inspect(Enum.fetch!(%{a: 1}, 7), pretty: true) end)

    show(fn -> inspect(Enum.fetch!(MapSet.new([1]), 7), pretty: true) end)

    show(fn -> inspect(Enum.count_until([1, 2], 0), pretty: true) end)

    show(fn -> inspect(Enum.count_until([1, 2], -1), pretty: true) end)

    show(fn -> inspect(Enum.count_until([1, 2], fn x -> x > 0 end, 0), pretty: true) end)

    show(fn -> inspect(Enum.count_until(1..5, 0), pretty: true) end)

    :ok
  end

  def orders() do
    show(fn -> inspect(Enum.sort([3, 1, 2], :other), pretty: true) end)

    show(fn -> inspect(Enum.sort([3], :other), pretty: true) end)

    show(fn -> inspect(Enum.sort_by([3, 1, 2], fn x -> x end, :other), pretty: true) end)

    :ok
  end

  def main() do
    chunks()
    steps()
    slices()
    empties()
    bounds()
    orders()
  end
end

Main.main()
