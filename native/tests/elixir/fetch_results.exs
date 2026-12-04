defmodule FetchResults do
  def look(table, key) do
    Map.fetch(table, key)
  end

  def describe(found) do
    case found do
      {:ok, value} -> "found #{value}"
      :error -> "nothing"
    end
  end

  def number(text) do
    case Integer.parse(text) do
      {n, ""} -> n
      {n, _rest} -> n * 10
      :error -> -1
    end
  end

  def main() do
    ages = %{"ann" => 31, "bo" => 25}
    IO.inspect(Map.fetch(ages, "ann"))
    IO.inspect(Map.fetch(ages, "cy"))
    found = look(ages, "bo")
    IO.inspect(found)
    IO.puts(describe(found))
    IO.puts(describe(look(ages, "dee")))
    IO.inspect(found == {:ok, 25})
    IO.inspect(look(ages, "dee") == :error)
    IO.inspect(Enum.map(["ann", "zed"], fn name -> Map.fetch(ages, name) end))
    IO.inspect(Keyword.fetch([a: 1, b: 2], :b))
    IO.inspect(Keyword.fetch([a: 1], :c))
    IO.inspect(Enum.fetch([10, 20, 30], 1))
    IO.inspect(Enum.fetch([10, 20, 30], -1))
    IO.inspect(Enum.fetch([10, 20, 30], 7))
    IO.inspect(ages |> Map.fetch("ann"))
    IO.inspect(Base.decode64("aGk="))
    IO.inspect(Base.decode64("!"))
    IO.inspect(Base.decode16("6869"))
    IO.inspect(Base.decode16("zz"))
    IO.inspect(Base.decode32(Base.encode32("hi")))
    IO.inspect(Base.url_decode64("aGk_"))
    IO.inspect(Path.safe_relative("a/../b"))
    IO.inspect(Path.safe_relative("../etc"))
    System.put_env("FETCH_RESULTS", "set")
    IO.inspect(System.fetch_env("FETCH_RESULTS"))
    IO.inspect(System.fetch_env("FETCH_RESULTS_UNSET"))
    IO.inspect(Integer.parse("12 apples"))
    IO.inspect(Integer.parse("apples"))
    IO.inspect(Integer.parse("ff", 16))
    parsed = Integer.parse("7")
    IO.inspect(parsed)
    IO.inspect(parsed == {7, ""})
    IO.inspect(Enum.map(["1", "2x", "y"], fn text -> number(text) end))
    IO.inspect(Float.parse("2.5"))
    IO.inspect(Float.parse("1.5e2 metres"))
    IO.inspect(Float.parse("metres"))
    IO.inspect(URI.decode("a%20b"))
    IO.inspect(URI.decode("100%zz"))
    IO.inspect(URI.decode_www_form("a+b%26c"))
    IO.inspect(String.upcase(URI.decode("a%2Fb")))
  end
end

FetchResults.main()
