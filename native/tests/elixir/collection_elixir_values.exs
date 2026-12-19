defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def sliced() do
    show(fn -> inspect(Enum.slice([1, 2, 3], -4, 1), pretty: true) end)

    show(fn -> inspect(Enum.slice([1, 2, 3], -4, 9_223_372_036_854_775_807), pretty: true) end)

    show(fn -> inspect(Enum.slice([1, 2, 3], -5, 9_223_372_036_854_775_807), pretty: true) end)

    show(fn -> inspect(Enum.slice([1, 2, 3], -9_223_372_036_854_775_808, 5), pretty: true) end)

    show(fn -> inspect(Enum.slice([1, 2, 3], -4..2//1), pretty: true) end)

    show(fn -> inspect(Enum.slice([1, 2, 3], -4..9_223_372_036_854_775_807//1), pretty: true) end)

    show(fn -> inspect(Enum.slice([1, 2, 3], -9_223_372_036_854_775_808..0//1), pretty: true) end)

    show(fn ->
      inspect(Enum.slice([1, 2, 3], -9_223_372_036_854_775_808..-2//1), pretty: true)
    end)

    show(fn -> inspect(Enum.slice([1, 2, 3], -9_223_372_036_854_775_808..5//2), pretty: true) end)

    show(fn -> inspect(Enum.slice(1..3, -4, 5), pretty: true) end)

    show(fn -> inspect(Enum.slice(1..3, -5, 5), pretty: true) end)

    show(fn -> inspect(Enum.slice(1..3, -9_223_372_036_854_775_808, 2), pretty: true) end)

    show(fn -> inspect(Enum.slice(1..3, -4..1//1), pretty: true) end)

    show(fn -> inspect(Enum.slice(1..3, -4..5//1), pretty: true) end)

    show(fn -> inspect(Enum.slice(1..3, -4..5//2), pretty: true) end)

    show(fn -> inspect(Enum.slice(1..3, -9_223_372_036_854_775_808..-1//1), pretty: true) end)

    show(fn -> inspect(Enum.slice(1..3, -9_223_372_036_854_775_808..-1//2), pretty: true) end)

    show(fn -> inspect(Enum.slice(10..1//-3, -5, 2), pretty: true) end)

    show(fn -> inspect(Enum.slice(10..1//-3, -9_223_372_036_854_775_808, 2), pretty: true) end)

    show(fn -> inspect(Enum.slice(10..1//-3, -9_223_372_036_854_775_808..0//1), pretty: true) end)

    show(fn ->
      inspect(Enum.slice(10..1//-3, -9_223_372_036_854_775_808..-2//1), pretty: true)
    end)

    show(fn ->
      inspect(Enum.slice(10..1//-3, -9_223_372_036_854_775_808..-1//2), pretty: true)
    end)

    show(fn -> inspect(Enum.slice(MapSet.new([1, 2, 3]), -4, 2), pretty: true) end)

    show(fn -> inspect(Enum.slice(MapSet.new([1, 2, 3]), -5, 2), pretty: true) end)

    show(fn ->
      inspect(Enum.slice(MapSet.new([1, 2, 3]), -9_223_372_036_854_775_808, 2), pretty: true)
    end)

    show(fn -> inspect(Enum.slice(MapSet.new([1, 2, 3]), -4..0//1), pretty: true) end)

    show(fn -> inspect(Enum.slice(MapSet.new([1, 2, 3]), -4..-2//1), pretty: true) end)

    show(fn -> inspect(Enum.slice(MapSet.new([1, 2, 3]), -4..-1//2), pretty: true) end)

    show(fn ->
      inspect(Enum.slice(MapSet.new([1, 2, 3]), -9_223_372_036_854_775_808..2//1), pretty: true)
    end)

    show(fn ->
      inspect(
        Enum.slice(
          MapSet.new([1, 2, 3]),
          -9_223_372_036_854_775_808..9_223_372_036_854_775_807//1
        ), pretty: true)
    end)

    show(fn -> inspect(Enum.slice([a: 1, b: 2, c: 3], -4, 1), pretty: true) end)

    show(fn -> inspect(Enum.slice([a: 1, b: 2, c: 3], -5, 1), pretty: true) end)

    show(fn ->
      inspect(Enum.slice([a: 1, b: 2, c: 3], -9_223_372_036_854_775_808, 1), pretty: true)
    end)

    show(fn ->
      inspect(
        Enum.slice([a: 1, b: 2, c: 3], -9_223_372_036_854_775_808, 9_223_372_036_854_775_807),
        pretty: true
      )
    end)

    show(fn -> inspect(Enum.slice([a: 1, b: 2, c: 3], -4..-1//1), pretty: true) end)

    show(fn -> inspect(Enum.slice([a: 1, b: 2, c: 3], -4..-1//2), pretty: true) end)

    show(fn ->
      inspect(Enum.slice([a: 1, b: 2, c: 3], -9_223_372_036_854_775_808..1//1), pretty: true)
    end)

    show(fn ->
      inspect(Enum.slice([a: 1, b: 2, c: 3], -9_223_372_036_854_775_808..5//1), pretty: true)
    end)

    show(fn ->
      inspect(Enum.slice([a: 1, b: 2, c: 3], -9_223_372_036_854_775_808..5//2), pretty: true)
    end)

    show(fn ->
      inspect(Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -4, 9_223_372_036_854_775_807),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -5, 9_223_372_036_854_775_807),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -9_223_372_036_854_775_808, 5),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -4..2//1), pretty: true)
    end)

    show(fn ->
      inspect(Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -4..9_223_372_036_854_775_807//1),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -9_223_372_036_854_775_808..0//1),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -9_223_372_036_854_775_808..-2//1),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Enum.slice(Stream.map([1, 2, 3], fn x -> x end), -9_223_372_036_854_775_808..-1//2),
        pretty: true
      )
    end)

    show(fn -> inspect(String.slice("abc", -1, 9_223_372_036_854_775_807), pretty: true) end)

    show(fn -> inspect(String.slice("abc", -4, 5), pretty: true) end)

    show(fn -> inspect(String.slice("abc", -5, 2), pretty: true) end)

    show(fn -> inspect(String.slice("abc", -9_223_372_036_854_775_808, 2), pretty: true) end)

    show(fn -> inspect(String.slice("abc", -4..1//1), pretty: true) end)

    show(fn -> inspect(String.slice("abc", -4..-2//1), pretty: true) end)

    show(fn -> inspect(String.slice("abc", -9_223_372_036_854_775_808..0//1), pretty: true) end)

    show(fn -> inspect(String.slice("abc", -9_223_372_036_854_775_808..-1//1), pretty: true) end)

    show(fn -> inspect(String.slice("abc", -9_223_372_036_854_775_808..-1//2), pretty: true) end)

    show(fn ->
      inspect(String.slice("héllo wörld", -9_223_372_036_854_775_808, 9_223_372_036_854_775_807),
        pretty: true
      )
    end)

    show(fn ->
      inspect(String.slice("héllo wörld", -9_223_372_036_854_775_808..2//1), pretty: true)
    end)

    show(fn ->
      inspect(String.slice("héllo wörld", -9_223_372_036_854_775_808..5//1), pretty: true)
    end)

    show(fn -> inspect(String.slice("👍🏽z", -3, 2), pretty: true) end)

    show(fn -> inspect(String.slice("👍🏽z", -4, 1), pretty: true) end)

    show(fn -> inspect(String.slice("👍🏽z", -5, 1), pretty: true) end)

    show(fn -> inspect(String.slice("👍🏽z", -5, 9_223_372_036_854_775_807), pretty: true) end)

    show(fn ->
      inspect(String.slice("👍🏽z", -9_223_372_036_854_775_808, 9_223_372_036_854_775_807),
        pretty: true
      )
    end)

    show(fn -> inspect(String.slice("👍🏽z", -3..-1//1), pretty: true) end)

    show(fn -> inspect(String.slice("👍🏽z", -3..9_223_372_036_854_775_807//1), pretty: true) end)

    show(fn -> inspect(String.slice("👍🏽z", -4..2//1), pretty: true) end)

    show(fn -> inspect(String.slice("👍🏽z", -4..9_223_372_036_854_775_807//1), pretty: true) end)

    show(fn -> inspect(String.slice("👍🏽z", -9_223_372_036_854_775_808..1//1), pretty: true) end)

    show(fn -> inspect(String.slice("👍🏽z", -9_223_372_036_854_775_808..5//1), pretty: true) end)

    :ok
  end

  def limits() do
    show(fn ->
      inspect(Enum.slice([1, 2, 3], -9_223_372_036_854_775_808..9_223_372_036_854_775_807),
        pretty: true
      )
    end)

    show(fn -> inspect(Version.parse("9223372036854775807.0.0"), pretty: true) end)

    show(fn -> inspect(Version.parse("1.0.0-9223372036854775808"), pretty: true) end)

    show(fn ->
      inspect(Version.compare("1.0.0-9223372036854775808", "1.0.0-9223372036854775807"),
        pretty: true
      )
    end)

    show(fn -> inspect(Version.match?("2.0.0", "~> 9223372036854775807.0"), pretty: true) end)

    show(fn -> inspect(Version.match?("2.0.0", "~> 1.9223372036854775807"), pretty: true) end)

    show(fn ->
      inspect(Version.match?("1.9223372036854775807.5", "~> 1.9223372036854775807.0"),
        pretty: true
      )
    end)

    show(fn -> inspect(String.slice("abc", 1, 9_223_372_036_854_775_807), pretty: true) end)

    show(fn -> inspect(String.slice("abc", -1, 9_223_372_036_854_775_807), pretty: true) end)

    show(fn -> inspect(String.slice("abc", -9_223_372_036_854_775_808, 2), pretty: true) end)

    show(fn ->
      inspect(String.slice("abc", -9_223_372_036_854_775_808..9_223_372_036_854_775_807),
        pretty: true
      )
    end)

    show(fn -> inspect(String.duplicate("abc", 9_223_372_036_854_775_807), pretty: true) end)

    show(fn -> inspect(String.duplicate("a", 2_305_843_009_213_693_952), pretty: true) end)

    show(fn -> inspect(String.duplicate("ab", 4_611_686_018_427_387_904), pretty: true) end)

    show(fn -> inspect(String.duplicate("👍🏽z", 9_223_372_036_854_775_807), pretty: true) end)

    show(fn -> inspect(String.to_atom(String.duplicate("a", 256)), pretty: true) end)

    show(fn -> inspect(String.to_atom(String.duplicate("é", 256)), pretty: true) end)

    show(fn -> inspect(List.to_atom(List.duplicate(97, 256)), pretty: true) end)

    show(fn -> inspect(Integer.parse("-9223372036854775808"), pretty: true) end)

    show(fn -> inspect(Integer.extended_gcd(0, 0), pretty: true) end)

    show(fn -> inspect(Version.parse("999999999999999.0.0"), pretty: true) end)

    show(fn -> inspect(Version.parse("9999999999999999.0.0"), pretty: true) end)

    show(fn -> inspect(Version.parse("99999999999999999.0.0"), pretty: true) end)

    show(fn -> inspect(Version.parse("999999999999999999.0.0"), pretty: true) end)

    show(fn -> inspect(Version.parse("1.0.0-999999999999999999"), pretty: true) end)

    show(fn -> inspect(Version.parse("1.0.0-99999999999999999999999999"), pretty: true) end)

    show(fn -> inspect(Version.parse_requirement("== 999999999999999999.0.0"), pretty: true) end)

    show(fn -> inspect(String.to_charlist(<<255>>), pretty: true) end)

    show(fn -> inspect(String.to_charlist("a" <> <<255>> <> "b"), pretty: true) end)

    show(fn -> inspect(String.to_charlist(<<0xE2, 0x82>>), pretty: true) end)

    show(fn -> inspect(to_charlist(<<255>>), pretty: true) end)

    show(fn -> inspect(String.codepoints(<<97, 255>>), pretty: true) end)

    :ok
  end

  def steps() do
    show(fn ->
      s = 0
      inspect(1..5//s, pretty: true)
    end)

    show(fn ->
      s = 0
      inspect(Enum.to_list(1..5//s), pretty: true)
    end)

    show(fn ->
      s = 0
      inspect(Enum.map(1..5//s, fn x -> x end), pretty: true)
    end)

    show(fn ->
      s = 0
      inspect(for x <- 1..5//s, do: x, pretty: true)
    end)

    show(fn ->
      s = 0
      inspect(Enum.count(1..5//s), pretty: true)
    end)

    show(fn ->
      s = 0
      inspect(Enum.sum(1..5//s), pretty: true)
    end)

    show(fn ->
      s = 0
      inspect(3 in 1..5//s, pretty: true)
    end)

    show(fn ->
      s = 0
      inspect(Enum.member?(1..5//s, 3), pretty: true)
    end)

    show(fn ->
      s = 0
      r = 1..5//s
      inspect(r.step, pretty: true)
    end)

    show(fn ->
      s = 0
      inspect(Range.size(1..5//s), pretty: true)
    end)

    show(fn ->
      s = 0
      inspect(Enum.slice([1, 2, 3], 0..2//s), pretty: true)
    end)

    show(fn ->
      s = 0
      inspect(String.slice("abc", 0..2//s), pretty: true)
    end)

    show(fn ->
      s = 0
      inspect(Enum.take(1..5//s, 2), pretty: true)
    end)

    show(fn ->
      s = 0
      inspect(Stream.map(1..5//s, fn x -> x end) |> Enum.to_list(), pretty: true)
    end)

    show(fn ->
      s = 0
      inspect(Enum.reduce(1..5//s, 0, fn x, a -> x + a end), pretty: true)
    end)

    show(fn ->
      s = 0
      inspect(inspect(1..5//s), pretty: true)
    end)

    show(fn ->
      s = 0
      inspect(Enum.zip(1..5//s, [1, 2]), pretty: true)
    end)

    :ok
  end

  def boolean_keys() do
    show(fn -> inspect(%{true => 1}, pretty: true) end)

    show(fn -> inspect(%{false => 1}, pretty: true) end)

    show(fn ->
      m = %{true => "a"}
      inspect(m, pretty: true)
    end)

    show(fn ->
      m = %{true => "a"}
      inspect([m], pretty: true)
    end)

    show(fn ->
      m = %{true => "a"}
      inspect({m, 1}, pretty: true)
    end)

    show(fn ->
      m = %{true => "a"}
      inspect(%{"k" => m}, pretty: true)
    end)

    show(fn ->
      m = %{true => "a"}
      inspect({:ok, m}, pretty: true)
    end)

    show(fn ->
      m = %{true => "a"}
      inspect(inspect(m, pretty: true), pretty: true)
    end)

    show(fn ->
      m = %{true => "a"}
      inspect(inspect(m, limit: 1), pretty: true)
    end)

    show(fn -> inspect(Enum.into([{true, 1}], %{}), pretty: true) end)

    show(fn -> inspect(Map.fetch!(%{true => 1}, false), pretty: true) end)

    show(fn ->
      x = true
      inspect(%{x => 1}, pretty: true)
    end)

    :ok
  end

  def keys_and_versions() do
    show(fn -> inspect(Map.get_and_update!(%{a: 1}, :b, fn _ -> :pop end), pretty: true) end)

    show(fn ->
      x = %{a: 1}
      inspect(%{x | b: 2}, pretty: true)
    end)

    show(fn ->
      x = %{a: 1}
      inspect(%{x | a: 2, b: 3}, pretty: true)
    end)

    show(fn ->
      x = %{a: 1, c: 0}
      inspect(%{x | b: 2, c: 3}, pretty: true)
    end)

    show(fn ->
      x = %{"a" => 1}
      inspect(%{x | "b" => 2}, pretty: true)
    end)

    show(fn ->
      x = %{1 => 1}
      inspect(%{x | 2 => 2}, pretty: true)
    end)

    show(fn ->
      x = %{a: %{b: 1}}
      inspect(%{x | a: %{x.a | c: 2}}, pretty: true)
    end)

    show(fn ->
      x = %{{1, 2} => 1}
      inspect(%{x | {1, 3} => 2}, pretty: true)
    end)

    show(fn -> inspect(Version.parse!("1.2.3+"), pretty: true) end)

    show(fn -> inspect(Version.parse("1.2.3+"), pretty: true) end)

    show(fn -> inspect(Version.parse("1.2.3+a+b"), pretty: true) end)

    show(fn -> inspect(Version.parse("1.2.3+a..b"), pretty: true) end)

    show(fn -> inspect(Version.parse("1.2.3-a_b"), pretty: true) end)

    show(fn -> inspect(Version.parse("1.2.3-01"), pretty: true) end)

    show(fn -> inspect(Version.parse("1.2.3-é"), pretty: true) end)

    show(fn -> inspect(Version.compare("1.2.3--5", "1.2.3-5"), pretty: true) end)

    show(fn -> inspect(Version.compare("1.2.3+", "1.2.3"), pretty: true) end)

    show(fn -> inspect(Version.match?("1.2.3+", "> 1.0.0"), pretty: true) end)

    show(fn -> inspect(Version.match?("2.0.0", "> 1.0.0+"), pretty: true) end)

    show(fn -> inspect(Version.match?("2.0.0", "> 1.0.0-01"), pretty: true) end)

    show(fn -> inspect(Version.parse_requirement("> 1.0.0+"), pretty: true) end)

    show(fn -> inspect(Version.parse_requirement("~> 1.2-rc.1"), pretty: true) end)

    show(fn -> inspect(Version.match?("1.2.0-rc.2", "~> 1.2-rc.1"), pretty: true) end)

    show(fn -> inspect(Version.parse!("1.0.0-9223372036854775808"), pretty: true) end)

    show(fn -> inspect(Version.parse("999999999999999.0.0"), pretty: true) end)

    show(fn -> inspect(Integer.extended_gcd(0, 0), pretty: true) end)

    show(fn -> inspect(Duration.from_iso8601("P-9223372036854775808Y"), pretty: true) end)

    show(fn -> inspect(String.to_charlist(<<255>>), pretty: true) end)

    show(fn -> inspect(String.to_charlist("a" <> <<255>> <> "b"), pretty: true) end)

    show(fn -> inspect(String.to_charlist(<<0xE2, 0x82>>), pretty: true) end)

    show(fn -> inspect(String.to_charlist(<<97, 0xF0, 0x9F>>), pretty: true) end)

    show(fn -> inspect(String.to_charlist(<<0xED, 0xA0, 0x80>>), pretty: true) end)

    show(fn -> inspect(String.to_charlist(<<0xEF, 0x41>>), pretty: true) end)

    show(fn -> inspect(String.to_charlist(<<0xC0, 0x80>>), pretty: true) end)

    show(fn -> inspect(to_charlist(<<255>>), pretty: true) end)

    show(fn -> inspect(String.codepoints(<<97, 255>>), pretty: true) end)

    show(fn -> inspect(String.codepoints(<<0xE2, 0x82>>), pretty: true) end)

    show(fn -> inspect(String.codepoints(<<0xE2, 0x82, 0x41>>), pretty: true) end)

    show(fn -> inspect(String.codepoints(<<0xF0, 0x9F, 0x41, 0x80>>), pretty: true) end)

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
