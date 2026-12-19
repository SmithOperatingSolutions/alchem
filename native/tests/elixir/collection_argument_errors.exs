defmodule Main do
  def lists() do
    try do
      IO.inspect(List.duplicate(1, -1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.first([]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.last([]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.to_integer(~c"x"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.to_integer(~c"10", 99))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.to_float(~c"x"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.to_atom([55296]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.to_string([55296]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.to_string([1114112]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.to_string([-1]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.ascii_printable?([1], -1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.ascii_printable?(~c"abc", 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(hd([]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(tl([]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.ascii_printable?([], -1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.duplicate([], -1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.ascii_printable?(~c"abc"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def maps() do
    try do
      IO.inspect(Map.fetch!(%{a: 1}, :b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.replace!(%{a: 1}, :b, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.update!(%{a: 1}, :b, fn x -> x end))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.pop!(%{a: 1}, :b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.pop!(%{{1, 2} => 1}, {3, 4}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.pop!(%{"a" => 1}, "b"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.fetch!(%{"a" => 1}, "b"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.replace!(%{"a" => 1}, "b", 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.update!(%{1 => 1}, 2, fn x -> x end))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.get_and_update(%{a: 1}, :a, fn _ -> :other end))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.get_and_update!(%{a: 1}, :a, fn _ -> :other end))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.get_and_update(%{a: 1}, :a, fn _ -> :pop end))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def keywords() do
    try do
      IO.inspect(Keyword.fetch!([a: 1], :b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.pop!([a: 1], :b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.replace!([a: 1], :b, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.update!([a: 1], :b, fn x -> x end))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.validate!([a: 1, c: 3], [:b]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.validate!([a: 1, c: 3], [b: 2]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def ranges() do
    try do
      IO.inspect(Range.new(1, 5, 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      a = 1
      b = 0
      IO.inspect(Range.new(a, 5, b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Range.new(1, 5, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def binaries() do
    try do
      n = 5
      IO.inspect(binary_part("abc", n, 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      n = 5
      IO.inspect(binary_part("abc", 0, n))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      n = -9
      IO.inspect(binary_part("abc", 1, n))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = -1
      IO.inspect(<<x::utf8>>)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = 55296
      IO.inspect(<<x::utf8>>)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = 1114112
      IO.inspect(<<x::utf8>>)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = 1
      y = -5
      IO.inspect(<<x, y::utf8>>)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = -5
      IO.inspect(<<x::utf16>>)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = -5
      IO.inspect(<<x::utf32>>)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = "abc"
      IO.inspect(<<x::binary-size(5)>>)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = 1
      y = "ab"
      IO.inspect(<<x, y::binary-size(3)>>)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = "ab"
      IO.inspect(<<x::binary-size(1)>>)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def numbers() do
    try do
      IO.inspect(Integer.digits(10, 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Integer.undigits([1, 2], 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Integer.undigits([1, 5], 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Integer.undigits([1, -5], 10))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Integer.to_string(10, 99))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Integer.parse("10", 99))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Integer.pow(2, -1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Integer.floor_div(1, 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Integer.mod(1, 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Float.round(1.5, 16))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Float.round(1.5, -1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Float.ceil(1.5, 16))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Float.floor(1.5, -1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = 5
      IO.inspect(cond do x == 1 -> 2 end)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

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
