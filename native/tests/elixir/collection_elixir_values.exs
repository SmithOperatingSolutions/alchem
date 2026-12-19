defmodule Main do
  def sliced() do
    try do
      IO.inspect(Enum.slice([1, 2, 3], -4, 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([1, 2, 3], -4, 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([1, 2, 3], -5, 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([1, 2, 3], -9_223_372_036_854_775_808, 5))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([1, 2, 3], -4..2//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([1, 2, 3], -4..9_223_372_036_854_775_807//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([1, 2, 3], -9_223_372_036_854_775_808..0//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([1, 2, 3], -9_223_372_036_854_775_808..-2//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([1, 2, 3], -9_223_372_036_854_775_808..5//2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(1..3, -4, 5))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(1..3, -5, 5))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(1..3, -9_223_372_036_854_775_808, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(1..3, -4..1//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(1..3, -4..5//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(1..3, -4..5//2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(1..3, -9_223_372_036_854_775_808..-1//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(1..3, -9_223_372_036_854_775_808..-1//2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(10..1//-3, -5, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(10..1//-3, -9_223_372_036_854_775_808, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(10..1//-3, -9_223_372_036_854_775_808..0//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(10..1//-3, -9_223_372_036_854_775_808..-2//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(10..1//-3, -9_223_372_036_854_775_808..-1//2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(MapSet.new([1, 2, 3]), -4, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(MapSet.new([1, 2, 3]), -5, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(MapSet.new([1, 2, 3]), -9_223_372_036_854_775_808, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(MapSet.new([1, 2, 3]), -4..0//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(MapSet.new([1, 2, 3]), -4..-2//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(MapSet.new([1, 2, 3]), -4..-1//2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(MapSet.new([1, 2, 3]), -9_223_372_036_854_775_808..2//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        Enum.slice(
          MapSet.new([1, 2, 3]),
          -9_223_372_036_854_775_808..9_223_372_036_854_775_807//1
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([a: 1, b: 2, c: 3], -4, 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([a: 1, b: 2, c: 3], -5, 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([a: 1, b: 2, c: 3], -9_223_372_036_854_775_808, 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        Enum.slice([a: 1, b: 2, c: 3], -9_223_372_036_854_775_808, 9_223_372_036_854_775_807)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([a: 1, b: 2, c: 3], -4..-1//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([a: 1, b: 2, c: 3], -4..-1//2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([a: 1, b: 2, c: 3], -9_223_372_036_854_775_808..1//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([a: 1, b: 2, c: 3], -9_223_372_036_854_775_808..5//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice([a: 1, b: 2, c: 3], -9_223_372_036_854_775_808..5//2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -4, 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -5, 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -9_223_372_036_854_775_808, 5))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -4..2//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -4..9_223_372_036_854_775_807//1)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -9_223_372_036_854_775_808..0//1)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -9_223_372_036_854_775_808..-2//1)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -9_223_372_036_854_775_808..-1//2)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("abc", -1, 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("abc", -4, 5))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("abc", -5, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("abc", -9_223_372_036_854_775_808, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("abc", -4..1//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("abc", -4..-2//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("abc", -9_223_372_036_854_775_808..0//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("abc", -9_223_372_036_854_775_808..-1//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("abc", -9_223_372_036_854_775_808..-1//2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        String.slice("héllo wörld", -9_223_372_036_854_775_808, 9_223_372_036_854_775_807)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("héllo wörld", -9_223_372_036_854_775_808..2//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("héllo wörld", -9_223_372_036_854_775_808..5//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("👍🏽z", -3, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("👍🏽z", -4, 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("👍🏽z", -5, 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("👍🏽z", -5, 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("👍🏽z", -9_223_372_036_854_775_808, 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("👍🏽z", -3..-1//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("👍🏽z", -3..9_223_372_036_854_775_807//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("👍🏽z", -4..2//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("👍🏽z", -4..9_223_372_036_854_775_807//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("👍🏽z", -9_223_372_036_854_775_808..1//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("👍🏽z", -9_223_372_036_854_775_808..5//1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def limits() do
    try do
      IO.inspect(Enum.slice([1, 2, 3], -9_223_372_036_854_775_808..9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse("9223372036854775807.0.0"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse("1.0.0-9223372036854775808"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.compare("1.0.0-9223372036854775808", "1.0.0-9223372036854775807"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.match?("2.0.0", "~> 9223372036854775807.0"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.match?("2.0.0", "~> 1.9223372036854775807"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.match?("1.9223372036854775807.5", "~> 1.9223372036854775807.0"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("abc", 1, 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("abc", -1, 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("abc", -9_223_372_036_854_775_808, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.slice("abc", -9_223_372_036_854_775_808..9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.duplicate("abc", 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.duplicate("a", 2_305_843_009_213_693_952))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.duplicate("ab", 4_611_686_018_427_387_904))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.duplicate("👍🏽z", 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.to_atom(String.duplicate("a", 256)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.to_atom(String.duplicate("é", 256)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.to_atom(List.duplicate(97, 256)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Integer.parse("-9223372036854775808"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Integer.extended_gcd(0, 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse("999999999999999.0.0"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse("9999999999999999.0.0"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse("99999999999999999.0.0"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse("999999999999999999.0.0"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse("1.0.0-999999999999999999"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse("1.0.0-99999999999999999999999999"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse_requirement("== 999999999999999999.0.0"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.to_charlist(<<255>>))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.to_charlist("a" <> <<255>> <> "b"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.to_charlist(<<0xE2, 0x82>>))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(to_charlist(<<255>>))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.codepoints(<<97, 255>>))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def steps() do
    try do
      s = 0
      IO.inspect(1..5//s)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      IO.inspect(Enum.to_list(1..5//s))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      IO.inspect(Enum.map(1..5//s, fn x -> x end))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      IO.inspect(for x <- 1..5//s, do: x)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      IO.inspect(Enum.count(1..5//s))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      IO.inspect(Enum.sum(1..5//s))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      IO.inspect(3 in 1..5//s)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      IO.inspect(Enum.member?(1..5//s, 3))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      r = 1..5//s
      IO.inspect(r.step)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      IO.inspect(Range.size(1..5//s))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      IO.inspect(Enum.slice([1, 2, 3], 0..2//s))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      IO.inspect(String.slice("abc", 0..2//s))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      IO.inspect(Enum.take(1..5//s, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      IO.inspect(Stream.map(1..5//s, fn x -> x end) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      IO.inspect(Enum.reduce(1..5//s, 0, fn x, a -> x + a end))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      IO.inspect(inspect(1..5//s))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      s = 0
      IO.inspect(Enum.zip(1..5//s, [1, 2]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def boolean_keys() do
    try do
      IO.inspect(%{true => 1})
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(%{false => 1})
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      m = %{true => "a"}
      IO.inspect(m)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      m = %{true => "a"}
      IO.inspect([m])
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      m = %{true => "a"}
      IO.inspect({m, 1})
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      m = %{true => "a"}
      IO.inspect(%{"k" => m})
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      m = %{true => "a"}
      IO.inspect({:ok, m})
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      m = %{true => "a"}
      IO.inspect(inspect(m, pretty: true))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      m = %{true => "a"}
      IO.inspect(inspect(m, limit: 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.into([{true, 1}], %{}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.fetch!(%{true => 1}, false))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = true
      IO.inspect(%{x => 1})
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def keys_and_versions() do
    try do
      IO.inspect(Map.get_and_update!(%{a: 1}, :b, fn _ -> :pop end))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = %{a: 1}
      IO.inspect(%{x | b: 2})
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = %{a: 1}
      IO.inspect(%{x | a: 2, b: 3})
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = %{a: 1, c: 0}
      IO.inspect(%{x | b: 2, c: 3})
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = %{"a" => 1}
      IO.inspect(%{x | "b" => 2})
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = %{1 => 1}
      IO.inspect(%{x | 2 => 2})
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = %{a: %{b: 1}}
      IO.inspect(%{x | a: %{x.a | c: 2}})
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = %{{1, 2} => 1}
      IO.inspect(%{x | {1, 3} => 2})
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse!("1.2.3+"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse("1.2.3+"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse("1.2.3+a+b"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse("1.2.3+a..b"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse("1.2.3-a_b"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse("1.2.3-01"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse("1.2.3-é"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.compare("1.2.3--5", "1.2.3-5"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.compare("1.2.3+", "1.2.3"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.match?("1.2.3+", "> 1.0.0"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.match?("2.0.0", "> 1.0.0+"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.match?("2.0.0", "> 1.0.0-01"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse_requirement("> 1.0.0+"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse_requirement("~> 1.2-rc.1"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.match?("1.2.0-rc.2", "~> 1.2-rc.1"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse!("1.0.0-9223372036854775808"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse("999999999999999.0.0"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Integer.extended_gcd(0, 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Duration.from_iso8601("P-9223372036854775808Y"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.to_charlist(<<255>>))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.to_charlist("a" <> <<255>> <> "b"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.to_charlist(<<0xE2, 0x82>>))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.to_charlist(<<97, 0xF0, 0x9F>>))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.to_charlist(<<0xED, 0xA0, 0x80>>))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.to_charlist(<<0xEF, 0x41>>))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.to_charlist(<<0xC0, 0x80>>))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(to_charlist(<<255>>))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.codepoints(<<97, 255>>))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.codepoints(<<0xE2, 0x82>>))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.codepoints(<<0xE2, 0x82, 0x41>>))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.codepoints(<<0xF0, 0x9F, 0x41, 0x80>>))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def main() do
    sliced()
    limits()
    steps()
    boolean_keys()
    keys_and_versions()
  end
end

Main.main()
