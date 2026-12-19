defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def lists() do
    show(fn -> inspect(List.duplicate(1, -1), pretty: true) end)

    show(fn -> inspect(List.first([]), pretty: true) end)

    show(fn -> inspect(List.last([]), pretty: true) end)

    show(fn -> inspect(List.to_integer(~c"x"), pretty: true) end)

    show(fn -> inspect(List.to_integer(~c"10", 99), pretty: true) end)

    show(fn -> inspect(List.to_float(~c"x"), pretty: true) end)

    show(fn -> inspect(List.to_atom([55296]), pretty: true) end)

    show(fn -> inspect(List.to_string([55296]), pretty: true) end)

    show(fn -> inspect(List.to_string([1_114_112]), pretty: true) end)

    show(fn -> inspect(List.to_string([-1]), pretty: true) end)

    show(fn -> inspect(List.ascii_printable?([1], -1), pretty: true) end)

    show(fn -> inspect(List.ascii_printable?(~c"abc", 2), pretty: true) end)

    show(fn -> inspect(hd([]), pretty: true) end)

    show(fn -> inspect(tl([]), pretty: true) end)

    show(fn -> inspect(List.ascii_printable?([], -1), pretty: true) end)

    show(fn -> inspect(List.duplicate([], -1), pretty: true) end)

    show(fn -> inspect(List.ascii_printable?(~c"abc"), pretty: true) end)

    :ok
  end

  def maps() do
    show(fn -> inspect(Map.fetch!(%{a: 1}, :b), pretty: true) end)

    show(fn -> inspect(Map.replace!(%{a: 1}, :b, 2), pretty: true) end)

    show(fn -> inspect(Map.update!(%{a: 1}, :b, fn x -> x end), pretty: true) end)

    show(fn -> inspect(Map.pop!(%{a: 1}, :b), pretty: true) end)

    show(fn -> inspect(Map.pop!(%{{1, 2} => 1}, {3, 4}), pretty: true) end)

    show(fn -> inspect(Map.pop!(%{"a" => 1}, "b"), pretty: true) end)

    show(fn -> inspect(Map.fetch!(%{"a" => 1}, "b"), pretty: true) end)

    show(fn -> inspect(Map.replace!(%{"a" => 1}, "b", 2), pretty: true) end)

    show(fn -> inspect(Map.update!(%{1 => 1}, 2, fn x -> x end), pretty: true) end)

    show(fn -> inspect(Map.get_and_update(%{a: 1}, :a, fn _ -> :other end), pretty: true) end)

    show(fn -> inspect(Map.get_and_update!(%{a: 1}, :a, fn _ -> :other end), pretty: true) end)

    show(fn -> inspect(Map.get_and_update(%{a: 1}, :a, fn _ -> :pop end), pretty: true) end)

    :ok
  end

  def keywords() do
    show(fn -> inspect(Keyword.fetch!([a: 1], :b), pretty: true) end)

    show(fn -> inspect(Keyword.pop!([a: 1], :b), pretty: true) end)

    show(fn -> inspect(Keyword.replace!([a: 1], :b, 2), pretty: true) end)

    show(fn -> inspect(Keyword.update!([a: 1], :b, fn x -> x end), pretty: true) end)

    show(fn -> inspect(Keyword.validate!([a: 1, c: 3], [:b]), pretty: true) end)

    show(fn -> inspect(Keyword.validate!([a: 1, c: 3], b: 2), pretty: true) end)

    :ok
  end

  def ranges() do
    show(fn -> inspect(Range.new(1, 5, 0), pretty: true) end)

    show(fn ->
      a = 1
      b = 0
      inspect(Range.new(a, 5, b), pretty: true)
    end)

    show(fn -> inspect(Range.new(1, 5, 2), pretty: true) end)

    :ok
  end

  def binaries() do
    show(fn ->
      n = 5
      inspect(binary_part("abc", n, 1), pretty: true)
    end)

    show(fn ->
      n = 5
      inspect(binary_part("abc", 0, n), pretty: true)
    end)

    show(fn ->
      n = -9
      inspect(binary_part("abc", 1, n), pretty: true)
    end)

    show(fn ->
      x = -1
      inspect(<<x::utf8>>, pretty: true)
    end)

    show(fn ->
      x = 55296
      inspect(<<x::utf8>>, pretty: true)
    end)

    show(fn ->
      x = 1_114_112
      inspect(<<x::utf8>>, pretty: true)
    end)

    show(fn ->
      x = 1
      y = -5
      inspect(<<x, y::utf8>>, pretty: true)
    end)

    show(fn ->
      x = -5
      inspect(<<x::utf16>>, pretty: true)
    end)

    show(fn ->
      x = -5
      inspect(<<x::utf32>>, pretty: true)
    end)

    show(fn ->
      x = "abc"
      inspect(<<x::binary-size(5)>>, pretty: true)
    end)

    show(fn ->
      x = 1
      y = "ab"
      inspect(<<x, y::binary-size(3)>>, pretty: true)
    end)

    show(fn ->
      x = "ab"
      inspect(<<x::binary-size(1)>>, pretty: true)
    end)

    :ok
  end

  def numbers() do
    show(fn -> inspect(Integer.digits(10, 1), pretty: true) end)

    show(fn -> inspect(Integer.undigits([1, 2], 1), pretty: true) end)

    show(fn -> inspect(Integer.undigits([1, 5], 2), pretty: true) end)

    show(fn -> inspect(Integer.undigits([1, -5], 10), pretty: true) end)

    show(fn -> inspect(Integer.to_string(10, 99), pretty: true) end)

    show(fn -> inspect(Integer.parse("10", 99), pretty: true) end)

    show(fn -> inspect(Integer.pow(2, -1), pretty: true) end)

    show(fn -> inspect(Integer.floor_div(1, 0), pretty: true) end)

    show(fn -> inspect(Integer.mod(1, 0), pretty: true) end)

    show(fn -> inspect(Float.round(1.5, 16), pretty: true) end)

    show(fn -> inspect(Float.round(1.5, -1), pretty: true) end)

    show(fn -> inspect(Float.ceil(1.5, 16), pretty: true) end)

    show(fn -> inspect(Float.floor(1.5, -1), pretty: true) end)

    show(fn ->
      x = 5

      inspect(
        cond do
          x == 1 -> 2
        end,
        pretty: true
      )
    end)

    :ok
  end

  def main() do
    lists()
    maps()
    keywords()
    ranges()
    binaries()
    numbers()
  end
end

Main.main()
